-----------------------------------
-- Area: Lufaise Meadows
--   NM: Flockbock
-- Ported from LSB ee1f794: enmity reset after skill 269 (Petribreath)
-----------------------------------
require("scripts/globals/status");

function onMobInitialize(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 50);
    mob:addMod(MOD_STORETP, 25);
end;

function onMobSpawn(mob)
    mob:setRespawnTime(math.random(3600, 7200));
end;

function onMobWeaponSkill(mob, target, skill)
    if (skill:getID() == 269) then
        mob:resetEnmity(target);
    end
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(3600, 7200));
end;
