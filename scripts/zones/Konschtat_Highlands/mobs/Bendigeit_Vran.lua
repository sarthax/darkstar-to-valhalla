-----------------------------------
-- Area: Konschtat Highlands
--   NM: Bendigeit Vran
-- Ported from LSB ee1f794 scripts/zones/Konschtat_Highlands/mobs/Bendigeit_Vran.lua
-- Spawn: scripted via Zone.lua onGameHour (night + new moon + cooldown).
-- Skipped: xi.hunts, additional-effect EVASION_DOWN table
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- (AE EVASION_DOWN not ported — no DSP AE table helper used here)
end;

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    -- LSB: night + NEW_MOON only. DSP: low moon phase as new-moon stand-in.
    local hour = VanadielHour();
    local moon = VanadielMoonPhase();
    if ((hour >= 5 and hour < 17) or moon > 5) then
        DespawnMob(mob:getID());
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setLocalVar("cooldown", os.time() + (144 * 13)); -- 13 vanadiel hours
end;
