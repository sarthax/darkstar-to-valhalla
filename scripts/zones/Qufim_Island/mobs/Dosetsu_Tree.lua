-----------------------------------
-- Area: Qufim Island
--   NM: Dosetsu Tree
-- Ported from LSB ee1f794: NO_MOVE rooted at spawn; releases on engage.
-- Immunities: DB-only (pool 1093).
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_NO_MOVE, 1);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    mob:setMobMod(MOBMOD_NO_MOVE, 0);
end;

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    -- Re-root once back within 2 yalms of spawn
    local spawn = mob:getSpawnPos();
    local dx = mob:getXPos() - spawn.x;
    local dz = mob:getZPos() - spawn.z;
    if ((dx * dx + dz * dz) <= 4) then
        mob:setMobMod(MOBMOD_NO_MOVE, 1);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
