/*
 * Racing-only map runtime bridge and isolated SQL connection.
 */
#include "chocoboracingutils.h"
#include "racingpayloadcrypto.h"

#include <algorithm>
#include <chrono>
#include <mutex>
#include <vector>
#include <ctime>

#ifndef CHOCOBO_RACING_CODEC_TEST
#ifdef WIN32
#include <winsock2.h>
#endif
#include <mysql.h>
#include "../../common/showmsg.h"
#include "../lua/luautils.h"
#endif

namespace
{
#ifndef CHOCOBO_RACING_CODEC_TEST
    MYSQL* racingDb = nullptr;
    bool enabled = false;
    struct { std::string user, password, host, database; uint16_t port = 0; } db;
    time_t retryAfter = 0;

    void disconnect()
    {
        if (racingDb)
        {
            mysql_close(racingDb); // an open transaction is rolled back by the server
            racingDb = nullptr;
        }
    }

    bool connect()
    {
        if (racingDb)
        {
            return true;
        }
        racingDb = mysql_init(nullptr);
        if (!racingDb)
        {
            return false;
        }
        // short timeouts: the tick runs on the main loop
        const unsigned int seconds = 2; // the client library repeats a timed-out read, so one stall costs about three times this
        mysql_options(racingDb, MYSQL_OPT_CONNECT_TIMEOUT, reinterpret_cast<const char*>(&seconds));
        mysql_options(racingDb, MYSQL_OPT_READ_TIMEOUT, reinterpret_cast<const char*>(&seconds));
        mysql_options(racingDb, MYSQL_OPT_WRITE_TIMEOUT, reinterpret_cast<const char*>(&seconds));
        if (!mysql_real_connect(racingDb, db.host.c_str(), db.user.c_str(), db.password.c_str(), db.database.c_str(), db.port, nullptr, 0))
        {
            disconnect();
            return false;
        }
        return true;
    }
    std::mutex serviceMutex;
#endif
#ifndef CHOCOBO_RACING_CODEC_TEST
    std::string integrityKey;

    void clearKey()
    {
        volatile char* bytes = integrityKey.empty() ? nullptr : &integrityKey[0];
        for (size_t i = 0; i < integrityKey.size(); ++i)
        {
            bytes[i] = 0;
        }
        integrityKey.clear();
        integrityKey.shrink_to_fit();
    }
#endif
}

namespace chocoboracingutils
{
#ifndef CHOCOBO_RACING_CODEC_TEST
    bool SignConfiguredPayload(const char* payload, size_t payloadLength, unsigned char signature[32])
    {
        return racingpayloadcrypto::SignPayload(integrityKey.data(), integrityKey.size(),
                                                payload, payloadLength, signature);
    }

    bool VerifyConfiguredPayload(const char* payload, size_t payloadLength,
                                 const unsigned char* signature, size_t signatureLength)
    {
        return racingpayloadcrypto::VerifyPayload(integrityKey.data(), integrityKey.size(),
            payload, payloadLength, signature, signatureLength);
    }

    bool Initialize(const ChocoboRacingConfig& config, const char* user, const char* password,
                    const char* host, uint16_t port, const char* database)
    {
        std::lock_guard<std::mutex> lock(serviceMutex);
        if (!config.enabled)
        {
            enabled = false;
            clearKey();
            return true;
        }
        if (!luautils::LuaHandle || config.period < 6 || config.fieldSeed == 0
            || config.fieldSeed >= 2147483647 || config.simulatorSeed == 0
            || config.simulatorSeed >= 2147483647 || config.fieldSeed == config.simulatorSeed
            || config.integrityKey.size() < 32 || config.integrityKey.size() > 4096
            || !(config.registrationOpen < config.registrationClose
                && config.registrationClose < config.bettingClose
                && config.bettingClose < config.bettingCloseNotice
                && config.bettingCloseNotice < config.start
                && config.start < config.finish && config.finish < config.period))
        {
            ShowError("Chocobo racing configuration is invalid; service remains disabled.\n");
            return false;
        }
        integrityKey = config.integrityKey;

        db.user = user;
        db.password = password;
        db.host = host;
        db.port = port;
        db.database = database;
        // No schema is created here: absent or incompatible schema fails closed.
        bool schema = false;
        const char* marker = "SELECT schema_version FROM circuit_schema_version WHERE component='chocobo-racing'";
        if (connect() && mysql_query(racingDb, marker) == 0)
        {
            if (MYSQL_RES* result = mysql_store_result(racingDb))
            {
                MYSQL_ROW row = mysql_fetch_row(result);
                schema = row && row[0] && std::string(row[0]) == "1";
                mysql_free_result(result);
            }
        }
        if (!schema)
        {
            disconnect();
            clearKey();
            ShowError("Chocobo racing schema is missing or incompatible; service remains disabled.\n");
            return false;
        }
        if (!luautils::InitializeChocoboRacing(config))
        {
            disconnect();
            clearKey();
            ShowError("Chocobo racing service failed to start; service remains disabled.\n");
            return false;
        }
        enabled = true;
        ShowStatus("Chocobo racing service started\n");
        return true;
    }

    // chocoboRacingQuery(sql) -> rows, affected. Any failure drops the connection and raises.
    // After a failed or timed-out query nothing else touches the racing database for a while, so one stalled
    // database costs the map loop one timeout (about 3 s), not one per query in the tick.
    std::chrono::steady_clock::time_point backoffUntil{};
    int failures = 0;

    int Query(lua_State* L)
    {
        if (std::chrono::steady_clock::now() < backoffUntil)
        {
            return luaL_error(L, "racing storage is backing off after a failure");
        }
        size_t length = 0;
        const char* sql = lua_tolstring(L, 1, &length);
        MYSQL_RES* result = nullptr;
        bool ok = sql && connect() && mysql_real_query(racingDb, sql, (unsigned long)length) == 0;
        if (ok)
        {
            result = mysql_store_result(racingDb);
            ok = result || mysql_field_count(racingDb) == 0;
        }
        if (!ok)
        {
            char message[256];
            snprintf(message, sizeof(message), "racing query failed: %s", racingDb ? mysql_error(racingDb) : "no connection");
            disconnect();
            // 30 s, doubling to 120 s, so a database that stays down costs the map loop a few seconds per minute
            failures = std::min(failures + 1, 3);
            backoffUntil = std::chrono::steady_clock::now() + std::chrono::seconds(15 << failures);
            return luaL_error(L, "%s", message);
        }
        failures = 0;
        lua_newtable(L);
        if (result)
        {
            const unsigned int columns = mysql_num_fields(result);
            MYSQL_FIELD* fields = mysql_fetch_fields(result);
            int index = 0;
            while (MYSQL_ROW row = mysql_fetch_row(result))
            {
                unsigned long* lengths = mysql_fetch_lengths(result);
                lua_newtable(L);
                for (unsigned int i = 0; i < columns; ++i)
                {
                    if (row[i])
                    {
                        lua_pushlstring(L, row[i], lengths[i]);
                        lua_setfield(L, -2, fields[i].name);
                    }
                }
                lua_rawseti(L, -2, ++index);
            }
            mysql_free_result(result);
            lua_pushinteger(L, 0);
        }
        else
        {
            lua_pushinteger(L, (lua_Integer)mysql_affected_rows(racingDb));
        }
        return 2;
    }

    void Tick(int64_t unixSeconds)
    {
        std::lock_guard<std::mutex> lock(serviceMutex);
        if (!enabled || unixSeconds < retryAfter || std::chrono::steady_clock::now() < backoffUntil)
        {
            return;
        }
        const auto started = std::chrono::steady_clock::now();
        if (!connect())
        {
            ShowInfo("[ChocoboRacing] slow tick: %.1f ms (connect failed)\n", std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - started).count());
            failures = std::min(failures + 1, 3);
            retryAfter = (time_t)unixSeconds + (15 << failures); // the lifecycle replays the last 60 seconds of edges
            ShowError("Chocobo racing storage is unreachable; retrying.\n");
            return;
        }
        // Measure how long the racing tick holds the map loop; reported every 300 ticks.
        luautils::TickChocoboRacing(unixSeconds);
        const double milliseconds = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - started).count();
        static std::vector<double> window;
        window.push_back(milliseconds);
        if (milliseconds >= 250.0)
        {
            ShowInfo("[ChocoboRacing] slow tick: %.1f ms\n", milliseconds);
        }
        if (window.size() == 300)
        {
            std::vector<double> sorted(window);
            std::sort(sorted.begin(), sorted.end());
            double total = 0;
            for (double v : sorted) total += v;
            ShowInfo("[ChocoboRacing] tick time over 300 ticks: avg %.2f ms, p50 %.2f, p95 %.2f, p99 %.2f, max %.2f ms\n",
                     total / 300, sorted[149], sorted[284], sorted[296], sorted.back());
            window.clear();
        }
    }

    void Shutdown()
    {
        std::lock_guard<std::mutex> lock(serviceMutex);
        enabled = false;
        if (luautils::LuaHandle)
        {
            luautils::ShutdownChocoboRacing();
        }
        disconnect();
        clearKey();
    }

    bool Enabled()
    {
        return enabled;
    }

    int64_t Now()
    {
        return static_cast<int64_t>(std::time(nullptr));
    }
#endif
}
