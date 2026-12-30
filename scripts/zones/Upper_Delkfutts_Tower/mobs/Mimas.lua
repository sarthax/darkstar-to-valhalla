-----------------------------------
-- Area: Upper Delkfutt's Tower
--   NM: Mimas
-- Ported from LSB ee1f794: Hundred Fists (690) once below random 30-60% HP;
-- abilities disabled during Hundred Fists, re-enabled when effect ends.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:addListener("EFFECT_LOSE", "MIMAS_HUNDRED_FISTS_LOSE", function(mobArg, effect)
        if (effect:getType() == EFFECT_HUNDRED_FISTS) then
            mobArg:SetMobAbilityEnabled(true);
        end
    end);
end;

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
-- onMobWeaponSkill
-----------------------------------

function onMobWeaponSkill(target, mob, skill)
    if (skill:getID() == 690) then
        mob:SetMobAbilityEnabled(false);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
