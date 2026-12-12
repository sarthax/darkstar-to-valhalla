/*
 * Racing-only map runtime bridge and isolated SQL connection.
 */
#include "chocoboracingutils.h"
#include "racingpayloadcrypto.h"

#include <mutex>
#include <ctime>

#ifndef CHOCOBO_RACING_CODEC_TEST
#include "../../common/sql.h"
#include "../../common/showmsg.h"
#include "../lua/luautils.h"
#endif

namespace
{
#ifndef CHOCOBO_RACING_CODEC_TEST
    Sql_t* racingSql = nullptr;
    bool enabled = false;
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

        racingSql = Sql_Malloc();
        if (!racingSql || Sql_Connect(racingSql, user, password, host, port, database) == SQL_ERROR)
        {
            Sql_Free(racingSql);
            racingSql = nullptr;
            clearKey();
            ShowError("Chocobo racing storage connection failed; service remains disabled.\n");
            return false;
        }
        // Do not initialize schema here: absent/incompatible schema must fail closed.
        if (Sql_QueryStr(racingSql,
                "SELECT schema_version FROM circuit_schema_version WHERE component='chocobo-racing' LIMIT 1")
                == SQL_ERROR
            || Sql_NumRows(racingSql) != 1 || Sql_NextRow(racingSql) != SQL_SUCCESS
            || Sql_GetUIntData(racingSql, 0) != 1)
        {
            Sql_Free(racingSql);
            racingSql = nullptr;
            clearKey();
            ShowError("Chocobo racing schema is missing or incompatible; service remains disabled.\n");
            return false;
        }

        if (!luautils::InitializeChocoboRacing(config))
        {
            Sql_Free(racingSql);
            racingSql = nullptr;
            clearKey();
            return false;
        }
        lua_register(luautils::LuaHandle, "chocoboRacingSign", luautils::ChocoboRacingSign);
        lua_register(luautils::LuaHandle, "chocoboRacingVerify", luautils::ChocoboRacingVerify);
        enabled = false;
        ShowError("Chocobo racing repository binding is unavailable; service remains disabled.\n");
        Sql_Free(racingSql);
        racingSql = nullptr;
        clearKey();
        return false;
    }

    void Tick(int64_t unixSeconds)
    {
        std::lock_guard<std::mutex> lock(serviceMutex);
        if (!enabled || !racingSql)
        {
            return;
        }
        luautils::TickChocoboRacing(unixSeconds);
    }

    void Shutdown()
    {
        std::lock_guard<std::mutex> lock(serviceMutex);
        enabled = false;
        if (luautils::LuaHandle)
        {
            luautils::ShutdownChocoboRacing();
        }
        Sql_Free(racingSql);
        racingSql = nullptr;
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
