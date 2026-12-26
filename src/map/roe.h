/*
===========================================================================

  Records of Eminence: saved log, objective registry and event dispatch.
  Behaviour follows LandSandBoat's roeutils; objective rules live in
  scripts/globals/roe.lua.

===========================================================================
*/

#ifndef _ROE_H
#define _ROE_H

#include "../common/cbasetypes.h"

class CCharEntity;
class CMobEntity;

// Slots 0..29 hold the objectives a player has taken; slot 30 is reserved for timed objectives.
#define ROE_SLOTS      31
#define ROE_MAX_TAKEN  30
#define ROE_MAX_RECORD 4096

enum ROE_EVENT
{
    ROE_NONE    = 0,
    ROE_MOBKILL  = 1,
    ROE_EXPCHAIN = 2 // experience chain #5 or higher
};

// Stored as-is in chars.eminence
struct eminence_log_t
{
    uint16 active[ROE_SLOTS];
    uint32 progress[ROE_SLOTS];
    uint8  complete[ROE_MAX_RECORD / 8];
};

namespace roe
{
    bool  Enabled();
    void  Register(uint16 recordID, uint8 trigger, bool repeatable, bool monthly);
    void  CheckMonthly(CCharEntity* PChar); // clears monthly objectives when the JST month has changed

    void  Load(CCharEntity* PChar);
    void  SendLog(CCharEntity* PChar);
    void  SendUnity(CCharEntity* PChar);

    bool  Take(CCharEntity* PChar, uint16 recordID);       // from the client menu
    bool  Drop(CCharEntity* PChar, uint16 recordID);
    void  Claim(CCharEntity* PChar, uint16 recordID);

    bool  HasRecord(CCharEntity* PChar, uint16 recordID);
    int64 GetProgress(CCharEntity* PChar, uint16 recordID); // -1 when not taken
    bool  SetProgress(CCharEntity* PChar, uint16 recordID, uint32 progress);
    bool  GetCompleted(CCharEntity* PChar, uint16 recordID);
    void  SetCompleted(CCharEntity* PChar, uint16 recordID, bool keepTaken);
    uint16 GetNumCompleted(CCharEntity* PChar);

    void  OnMobKill(CCharEntity* PKiller, CMobEntity* PMob); // every alliance member in the zone
    void  OnExpChain(CCharEntity* PChar);
    void  OnRaceViewed(CCharEntity* PChar);
}

#endif
