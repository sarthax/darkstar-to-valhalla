---------------------------------------------
-- Blind Vortex
-- Family: Greater Bird / GiantBird
-- Description: Single-target slash. Additional Effect: Blind.
-- Source: LSB ee1f794 scripts/actions/mobskills/blind_vortex.lua (adapted to DSP API)
-- Shadows: LSB NUMSHADOWS_1
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 1;
    local accmod = 1;
    local dmgmod = 2.0;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_SLASH,MOBPARAM_1_SHADOW);

    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_BLINDNESS, 18, 0, 120);

    target:delHP(dmg);
    return dmg;
end;
