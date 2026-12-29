---------------------------------------------
-- Seismic Tail
-- Family: Orobon
-- Description: Physical AoE tail crush.
-- Source: LSB ee1f794 scripts/actions/mobskills/seismic_tail.lua (adapted to DSP API)
-- Shadows: LSB NUMSHADOWS_3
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
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_BLUNT,MOBPARAM_3_SHADOW);

    target:delHP(dmg);
    return dmg;
end;
