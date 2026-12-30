---------------------------------------------
--  Vitriolic Shower
--
--  Family: Wamouracampa (Brass Borer / Wamouracampa)
--  Description: Fire damage in a frontal cone. Additional effect: Burn.
--  Type: Magical (Fire)
--  Utsusemi/Blink absorb: Wipes shadows
--  Notes: LSB ee1f794 id 1820 (anim 1295, frontal cone 10).
--         base (getMainLvl()+2)*fTP 7.5; Burn power 30 tick 3 duration 60.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = 1;
    local info = MobMagicalMove(mob, target, skill, (mob:getMainLvl() + 2) * 7.5, ELE_FIRE, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_FIRE, MOBPARAM_WIPE_SHADOWS);

    MobStatusEffectMove(mob, target, EFFECT_BURN, 30, 3, 60);

    target:delHP(dmg);
    return dmg;
end;
