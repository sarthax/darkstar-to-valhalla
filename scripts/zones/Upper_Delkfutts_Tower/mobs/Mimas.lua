-----------------------------------
-- Area: Upper Delkfutt's Tower
--   NM: Mimas
-- Ported from LSB ee1f794: Hundred Fists (690) once below random 30-60% HP.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setLocalVar("[2hour]HPP", math.random(30, 60));
    mob:setLocalVar("[2hour]Used", 0);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    if (mob:getLocalVar("[2hour]Used") ~= 0) then
        return;
    end
    if (mob:getHPP() >= mob:getLocalVar("[2hour]HPP")) then
        return;
    end
    mob:setLocalVar("[2hour]Used", 1);
    mob:useMobAbility(690); -- hundred_fists
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
