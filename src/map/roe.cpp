/*
===========================================================================

  Records of Eminence: saved log, objective registry and event dispatch.

===========================================================================
*/

#include <string.h>
#include <time.h>
#include <array>

#include "../common/showmsg.h"
#include "../common/sql.h"

#include "roe.h"
#include "map.h"
#include "entities/charentity.h"
#include "entities/mobentity.h"
#include "lua/luautils.h"
#include "packets/roe_packets.h"
#include "utils/charutils.h"

namespace roe
{
    struct record_t
    {
        bool  implemented;
        bool  repeatable;
        uint8 trigger;
        bool  monthly;
    };

    static std::array<record_t, ROE_MAX_RECORD> Records{};
    static uint32 NumRecords = 0;
    static bool   Initialized = false;

    // Loads the objective list the first time it is needed
    static void Initialize()
    {
        if (Initialized)
        {
            return;
        }
        Initialized = true;

        lua_State* L = luautils::LuaHandle;
        if (luaL_loadfile(L, "scripts/globals/roe.lua") || lua_pcall(L, 0, 0, 0))
        {
            ShowError("roe::Initialize: %s\n", lua_tostring(L, -1));
            lua_pop(L, 1);
            return;
        }
        ShowStatus("Records of Eminence: %u objectives registered\n", NumRecords);
    }

    bool Enabled()
    {
        Initialize();
        return NumRecords > 0;
    }

    void Register(uint16 recordID, uint8 trigger, bool repeatable, bool monthly)
    {
        if (recordID == 0 || recordID >= ROE_MAX_RECORD)
        {
            return;
        }
        if (!Records[recordID].implemented)
        {
            ++NumRecords;
        }
        Records[recordID] = { true, repeatable, trigger, monthly };
    }

    void Load(CCharEntity* PChar)
    {
        PChar->m_eminenceLoaded = false;
        PChar->m_eminenceMonth  = 0;
        memset(&PChar->m_eminenceLog, 0, sizeof(PChar->m_eminenceLog));

        if (!Enabled())
        {
            return;
        }

        // Kept out of the main character query so a database without the column cannot block logins
        int32 ret = Sql_Query(SqlHandle, "SELECT eminence FROM chars WHERE charid = %u;", PChar->id);

        if (ret != SQL_ERROR && Sql_NumRows(SqlHandle) != 0 && Sql_NextRow(SqlHandle) == SQL_SUCCESS)
        {
            size_t length = 0;
            int8*  data   = nullptr;
            Sql_GetData(SqlHandle, 0, &data, &length);
            if (data != nullptr)
            {
                memcpy(&PChar->m_eminenceLog, data, length > sizeof(PChar->m_eminenceLog) ? sizeof(PChar->m_eminenceLog) : length);
            }
            PChar->m_eminenceLoaded = true;
        }
    }

    static void Save(CCharEntity* PChar)
    {
        if (!PChar->m_eminenceLoaded)
        {
            return;
        }

        int8 blob[sizeof(PChar->m_eminenceLog) * 2 + 1];
        Sql_EscapeStringLen(SqlHandle, blob, (const int8*)&PChar->m_eminenceLog, sizeof(PChar->m_eminenceLog));
        Sql_Query(SqlHandle, "UPDATE chars SET eminence = '%s' WHERE charid = %u;", blob, PChar->id);
    }

    // Retail resets monthly objectives with a version update; the first of the JST month stands in for it
    void CheckMonthly(CCharEntity* PChar)
    {
        if (!Enabled() || !PChar->m_eminenceLoaded)
        {
            return;
        }

        time_t jst  = time(nullptr) + 9 * 60 * 60;
        tm*    date = gmtime(&jst);
        uint32 month = (date->tm_year + 1900) * 100 + date->tm_mon + 1;

        if (PChar->m_eminenceMonth == month)
        {
            return;
        }
        PChar->m_eminenceMonth = month;

        if ((uint32)charutils::GetVar(PChar, "RoeMonth") == month)
        {
            return;
        }

        eminence_log_t& log = PChar->m_eminenceLog;
        for (uint16 id = 1; id < ROE_MAX_RECORD; ++id)
        {
            if (Records[id].monthly)
            {
                log.complete[id / 8] &= ~(1 << (id % 8));
            }
        }
        for (int slot = 0; slot < ROE_SLOTS; ++slot)
        {
            uint16 id = log.active[slot];
            if (id < ROE_MAX_RECORD && Records[id].monthly)
            {
                log.progress[slot] = 0;
            }
        }
        Save(PChar);
        Sql_Query(SqlHandle, "REPLACE INTO char_vars VALUES (%u, 'RoeMonth', %u);", PChar->id, month);
    }

    static void SendActive(CCharEntity* PChar)
    {
        PChar->pushPacket(new CRoeActiveLogPacket(PChar));
    }

    void SendUnity(CCharEntity* PChar)
    {
        PChar->pushPacket(new CRoeUnityPacket(PChar));
    }

    void SendLog(CCharEntity* PChar)
    {
        if (!Enabled() || !PChar->m_eminenceLoaded)
        {
            return;
        }

        CheckMonthly(PChar);
        SendUnity(PChar);
        SendActive(PChar);
        for (uint8 part = 0; part < 4; ++part)
        {
            PChar->pushPacket(new CRoeCompleteLogPacket(PChar, part));
        }
    }

    static int FindSlot(CCharEntity* PChar, uint16 recordID)
    {
        for (int slot = 0; slot < ROE_SLOTS; ++slot)
        {
            if (recordID != 0 && PChar->m_eminenceLog.active[slot] == recordID)
            {
                return slot;
            }
        }
        return -1;
    }

    bool HasRecord(CCharEntity* PChar, uint16 recordID)
    {
        return FindSlot(PChar, recordID) >= 0;
    }

    int64 GetProgress(CCharEntity* PChar, uint16 recordID)
    {
        CheckMonthly(PChar);
        int slot = FindSlot(PChar, recordID);
        return slot < 0 ? -1 : (int64)PChar->m_eminenceLog.progress[slot];
    }

    bool SetProgress(CCharEntity* PChar, uint16 recordID, uint32 progress)
    {
        int slot = FindSlot(PChar, recordID);
        if (slot < 0)
        {
            return false;
        }

        PChar->m_eminenceLog.progress[slot] = progress;
        SendActive(PChar);
        Save(PChar);
        return true;
    }

    bool GetCompleted(CCharEntity* PChar, uint16 recordID)
    {
        if (recordID >= ROE_MAX_RECORD)
        {
            return false;
        }
        return (PChar->m_eminenceLog.complete[recordID / 8] & (1 << (recordID % 8))) != 0;
    }

    uint16 GetNumCompleted(CCharEntity* PChar)
    {
        uint16 count = 0;
        for (uint16 id = 0; id < ROE_MAX_RECORD; ++id)
        {
            if (GetCompleted(PChar, id))
            {
                ++count;
            }
        }
        return count;
    }

    static bool RemoveRecord(CCharEntity* PChar, uint16 recordID)
    {
        int slot = FindSlot(PChar, recordID);
        if (slot < 0)
        {
            return false;
        }

        eminence_log_t& log = PChar->m_eminenceLog;
        log.active[slot]   = 0;
        log.progress[slot] = 0;

        // Keep the taken list packed for the client
        for (int i = slot; i < ROE_MAX_TAKEN - 1; ++i)
        {
            log.active[i]       = log.active[i + 1];
            log.progress[i]     = log.progress[i + 1];
            log.active[i + 1]   = 0;
            log.progress[i + 1] = 0;
        }
        return true;
    }

    void SetCompleted(CCharEntity* PChar, uint16 recordID, bool keepTaken)
    {
        if (recordID >= ROE_MAX_RECORD)
        {
            return;
        }

        if (keepTaken)
        {
            int slot = FindSlot(PChar, recordID);
            if (slot >= 0)
            {
                PChar->m_eminenceLog.progress[slot] = 0;
            }
        }
        else
        {
            RemoveRecord(PChar, recordID);
        }

        PChar->m_eminenceLog.complete[recordID / 8] |= (1 << (recordID % 8));

        // completing pays sparks, and the menu only shows the total it was last sent
        SendUnity(PChar);
        SendActive(PChar);
        for (uint8 part = 0; part < 4; ++part)
        {
            PChar->pushPacket(new CRoeCompleteLogPacket(PChar, part));
        }
        Save(PChar);
    }

    bool Take(CCharEntity* PChar, uint16 recordID)
    {
        CheckMonthly(PChar);
        if (!Enabled() || !PChar->m_eminenceLoaded || recordID >= ROE_MAX_RECORD || !Records[recordID].implemented)
        {
            return false;
        }
        if (HasRecord(PChar, recordID) || (GetCompleted(PChar, recordID) && !Records[recordID].repeatable))
        {
            return false;
        }

        for (int slot = 0; slot < ROE_MAX_TAKEN; ++slot)
        {
            if (PChar->m_eminenceLog.active[slot] == 0)
            {
                PChar->m_eminenceLog.active[slot]   = recordID;
                PChar->m_eminenceLog.progress[slot] = 0;
                SendActive(PChar);
                PChar->pushPacket(new CMessageBasicPacket(PChar, PChar, recordID, 0, MSGBASIC_ROE_START));
                Save(PChar);
                return true;
            }
        }
        return false;
    }

    bool Drop(CCharEntity* PChar, uint16 recordID)
    {
        if (!Enabled() || !RemoveRecord(PChar, recordID))
        {
            return false;
        }
        SendActive(PChar);
        Save(PChar);
        return true;
    }

    // Calls roeOnRecordTrigger(player, recordID, params). params is the table on top of the stack and is consumed.
    static void CallTrigger(CCharEntity* PChar, uint16 recordID)
    {
        lua_State* L = luautils::LuaHandle;

        lua_getglobal(L, "roeOnRecordTrigger");
        if (lua_isnil(L, -1))
        {
            lua_pop(L, 2);
            return;
        }
        lua_insert(L, -2); // function, params

        CLuaBaseEntity LuaPlayer(PChar);
        Lunar<CLuaBaseEntity>::push(L, &LuaPlayer);
        lua_insert(L, -2); // function, player, params
        lua_pushinteger(L, recordID);
        lua_insert(L, -2); // function, player, recordID, params

        if (lua_pcall(L, 3, 0, 0))
        {
            ShowError("roe::CallTrigger (record %u): %s\n", recordID, lua_tostring(L, -1));
            lua_pop(L, 1);
        }
    }

    void OnRaceViewed(CCharEntity* PChar)
    {
        if (!Enabled())
        {
            return;
        }

        CheckMonthly(PChar);

        lua_State* L = luautils::LuaHandle;
        lua_getglobal(L, "roeOnEvent");
        if (lua_isnil(L, -1))
        {
            lua_pop(L, 1);
            return;
        }

        CLuaBaseEntity LuaPlayer(PChar);
        Lunar<CLuaBaseEntity>::push(L, &LuaPlayer);
        lua_pushstring(L, "chocoboRace");

        if (lua_pcall(L, 2, 0, 0))
        {
            ShowError("roe::OnRaceViewed: %s\n", lua_tostring(L, -1));
            lua_pop(L, 1);
        }
    }

    void Claim(CCharEntity* PChar, uint16 recordID)
    {
        if (!Enabled() || !HasRecord(PChar, recordID))
        {
            return;
        }

        lua_State* L = luautils::LuaHandle;
        lua_newtable(L);
        lua_pushboolean(L, true);
        lua_setfield(L, -2, "claim");
        CallTrigger(PChar, recordID);
    }

    void OnMobKill(CCharEntity* PKiller, CMobEntity* PMob)
    {
        if (!Enabled())
        {
            return;
        }

        PKiller->ForAlliance([PKiller, PMob](CBattleEntity* PEntity)
        {
            if (PEntity->objtype != TYPE_PC || PEntity->getZone() != PKiller->getZone())
            {
                return;
            }
            CCharEntity* PChar = static_cast<CCharEntity*>(PEntity);

            CheckMonthly(PChar);

            // Completing an objective changes the list, so walk a copy
            uint16 taken[ROE_SLOTS];
            memcpy(taken, PChar->m_eminenceLog.active, sizeof(taken));

            bool xp = charutils::GetRealExp(PChar->GetMLevel(), PMob->GetMLevel()) > 0;

            for (uint16 recordID : taken)
            {
                if (recordID == 0 || recordID >= ROE_MAX_RECORD || Records[recordID].trigger != ROE_MOBKILL)
                {
                    continue;
                }

                lua_State* L = luautils::LuaHandle;
                lua_newtable(L);
                lua_pushboolean(L, xp);
                lua_setfield(L, -2, "mobXP");
                lua_pushstring(L, (const char*)PMob->GetName());
                lua_setfield(L, -2, "mobName");
                lua_pushinteger(L, PMob->m_Family);
                lua_setfield(L, -2, "mobFamily");
                CallTrigger(PChar, recordID);
            }
        });
    }

    void OnExpChain(CCharEntity* PChar)
    {
        if (!Enabled())
        {
            return;
        }

        CheckMonthly(PChar);

        uint16 taken[ROE_SLOTS];
        memcpy(taken, PChar->m_eminenceLog.active, sizeof(taken));

        for (uint16 recordID : taken)
        {
            if (recordID == 0 || recordID >= ROE_MAX_RECORD || Records[recordID].trigger != ROE_EXPCHAIN)
            {
                continue;
            }
            lua_newtable(luautils::LuaHandle);
            CallTrigger(PChar, recordID);
        }
    }
}
