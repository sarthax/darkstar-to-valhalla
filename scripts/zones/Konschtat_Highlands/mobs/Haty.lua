-----------------------------------
-- Area: Konschtat Highlands
--   NM: Haty
-- Ported from LSB ee1f794 scripts/zones/Konschtat_Highlands/mobs/Haty.lua
-- Immunities: DB-only in DSP (mob_pools.immunity); see sql/slices/nm-scripts-1/
-- Skipped: xi.hunts, addImmunity Lua, unsupported RES_RANK / SONG_SPELLCASTING_TIME mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: SILENCE, DARK_SLEEP
    -- Applied via mob_pools.immunity = 17 (SLEEP=1 SILENCE=16 STUN=8 etc.)
end;

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    -- LSB: despawn unless night + full moon. DSP: VanadielMoonPhase() 0-100;
    -- treat >= 90 as full moon (Claude: verify against client / live).
    local hour = VanadielHour();
    local phase = VanadielMoonPhase();
    if ((hour >= 5 and hour < 17) or phase < 90) then
        DespawnMob(mob:getID());
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module in this tree; skipped.
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    UpdateNMSpawnPoint(mob:getID());
    -- LSB cooldown localVar (13 vanadiel hours); spawn window still needs zone pop logic.
    mob:setLocalVar("cooldown", os.time() + (144 * 13));
end;
