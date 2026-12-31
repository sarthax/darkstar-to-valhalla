-----------------------------------
-- Frozen Mist
-- Ported from LandSandBoat.
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

-----------------------------------

function onMobSkillCheck(target, mob, skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local info = MobMagicalMove(mob, target, skill, (mob:getMainLvl() + 2) * 1.5, ELE_ICE, 1, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_ICE, MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);
    if (dmg > 0) then
        MobStatusEffectMove(mob, target, EFFECT_TERROR, 1, 0, 30);
    end
    mob:delStatusEffect(EFFECT_STONESKIN);
    mob:addStatusEffect(EFFECT_STONESKIN, 1500, 0, 180);
    return dmg;
end;
