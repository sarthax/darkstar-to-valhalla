---------------------------------------------
--  Artificial Gravity
--
--  Family: Gears
--  Description: Deals Light damage to targets in range. Additional Effect: Weight.
--  Type: Magical (Light)
--  Notes: LSB ee1f794. Shared script name for gravity tiers:
--         2038/2049 (_/1) weight 15, 2046 (_2) weight 30, 2043 (_3) weight 45.
--         Base (getMainLvl()+2)*fTP 2.0, ignore shadows.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local weight = 15;
    local sid = skill:getID();
    if (sid == 2046) then
        weight = 30; -- artificial_gravity_2
    elseif (sid == 2043) then
        weight = 45; -- artificial_gravity_3
    end

    MobStatusEffectMove(mob, target, EFFECT_WEIGHT, weight, 0, 60);

    local dmgmod = 1;
    local info = MobMagicalMove(mob, target, skill, (mob:getMainLvl() + 2) * 2, ELE_LIGHT, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_LIGHT, MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    return dmg;
end;
