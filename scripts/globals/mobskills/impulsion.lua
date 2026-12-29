---------------------------------------------
-- Impulsion
-- Family: Bahamut — Unaspected magical AoE + Petrify + Blind.
-- Source: LSB ee1f794 scripts/actions/mobskills/impulsion.lua (adapted to DSP API)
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
    local info = MobMagicalMove(mob,target,skill,mob:getMainLvl()*2.75,ELE_NONE,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_NONE,MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    MobStatusEffectMove(mob, target, EFFECT_PETRIFICATION, 1, 0, 15);
    MobStatusEffectMove(mob, target, EFFECT_BLINDNESS, 15, 0, 60);
    return dmg;
end;
