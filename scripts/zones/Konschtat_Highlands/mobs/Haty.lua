-----------------------------------
-- Area: Konschtat Highlands
--   NM: Haty
-- Ported from LSB ee1f794 scripts/zones/Konschtat_Highlands/mobs/Haty.lua
-- Immunities: DB-only in DSP (mob_pools.immunity); see sql/slices/nm-scripts-1/
-- Spawn: scripted via Zone.lua onGameHour (night + IsMoonFull + cooldown).
-- Skipped: xi.hunts, addImmunity Lua
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: SILENCE, DARK_SLEEP
    -- Applied via mob_pools.immunity = 17 (SLEEP=1 SILENCE=16)
end;

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    -- LSB: despawn unless night + full moon
    local hour = VanadielHour();
    if ((hour >= 5 and hour < 17) or (not IsMoonFull())) then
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
    -- 13 vanadiel hours — avoids double-pop same night
    mob:setLocalVar("cooldown", os.time() + (144 * 13));
end;
