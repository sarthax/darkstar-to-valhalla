---------------------------------------------
-- Giga Scream
-- Family: Roc / GiantBird
-- Description: Threefold physical attack on a single target.
-- Source: LSB ee1f794 scripts/actions/mobskills/giga_scream.lua (adapted to DSP API)
-- Shadows: LSB NUMSHADOWS_3 (always 3, not hitslanded)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 3;
    local accmod = 1;
    local dmgmod = 1.0;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_SLASH,MOBPARAM_3_SHADOW);
    target:delHP(dmg);
    return dmg;
end;
