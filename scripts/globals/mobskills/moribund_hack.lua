---------------------------------------------
--  Moribund Hack
--
--  Description: Severe area damage that leaves targets in red health. Inflicts Paralysis.
--  Type: Physical
--  Utsusemi/Blink absorb: Ignores shadows
--  Range: AoE around the mob
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");

function onMobSkillCheck(target, mob, skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local hp = target:getHP();
    local damage = hp - target:getMaxHP() * 0.2;
    if (damage < 0) then
        damage = hp * 0.5;
    end

    local dmg = MobFinalAdjustments(damage, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_SLASH, MOBPARAM_IGNORE_SHADOWS);
    MobStatusEffectMove(mob, target, EFFECT_PARALYSIS, 25, 0, 120);
    target:delHP(dmg);
    return dmg;
end;
