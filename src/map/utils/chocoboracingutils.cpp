/*
 * Racing-only map runtime bridge and isolated SQL connection.
 */
#include "chocoboracingutils.h"

#include <mutex>
#include <ctime>

#include "../../common/showmsg.h"
#include "../lua/luautils.h"

namespace
{
    Sql_t* racingSql = nullptr;
    bool enabled = false;
    std::mutex serviceMutex;

}

namespace chocoboracingutils
{
    bool Initialize(const ChocoboRacingConfig& config, const char* user, const char* password,
                    const char* host, uint16_t port, const char* database)
    {
        std::lock_guard<std::mutex> lock(serviceMutex);
        if (!config.enabled)
        {
            enabled = false;
            return true;
        }
        if (!luautils::LuaHandle || config.period < 6 || config.fieldSeed == 0
            || config.fieldSeed >= 2147483647 || config.simulatorSeed == 0
            || config.simulatorSeed >= 2147483647 || config.fieldSeed == config.simulatorSeed
            || !(config.registrationOpen < config.registrationClose
                && config.registrationClose < config.bettingClose
                && config.bettingClose < config.bettingCloseNotice
                && config.bettingCloseNotice < config.start
                && config.start < config.finish && config.finish < config.period))
        {
            ShowError("Chocobo racing configuration is invalid; service remains disabled.\n");
            return false;
        }

        racingSql = Sql_Malloc();
        if (!racingSql || Sql_Connect(racingSql, user, password, host, port, database) == SQL_ERROR)
        {
            Sql_Free(racingSql);
            racingSql = nullptr;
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
            ShowError("Chocobo racing schema is missing or incompatible; service remains disabled.\n");
            return false;
        }

        if (!luautils::InitializeChocoboRacing(config))
        {
            Sql_Free(racingSql);
            racingSql = nullptr;
            return false;
        }
        enabled = false;
        ShowError("Chocobo racing repository binding is unavailable; service remains disabled.\n");
        Sql_Free(racingSql);
        racingSql = nullptr;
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
    }

    bool Enabled()
    {
        return enabled;
    }

    int64_t Now()
    {
        return static_cast<int64_t>(std::time(nullptr));
    }
}
