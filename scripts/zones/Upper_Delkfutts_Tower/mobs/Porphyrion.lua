-----------------------------------
-- Area: Upper Delkfutt's Tower
--   NM: Porphyrion
-- Ported from LSB ee1f794: SPECIAL_SKILL catapult (658), standback mods;
-- EES Gigas (739) once below random 30-50% HP.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_SPECIAL_SKILL, 658); -- catapult
    mob:setMobMod(MOBMOD_SPECIAL_COOL, 14);
    mob:setMobMod(MOBMOD_STANDBACK_COOL, 6);
    mob:setMobMod(MOBMOD_HP_STANDBACK, 66);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setLocalVar("[2hour]HPP", math.random(30, 50));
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
    mob:useMobAbility(739); -- eagle_eye_shot (giga)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
