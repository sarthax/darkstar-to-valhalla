---------------------------------------------
-- Daze
-- Family: Automaton (Sharpshot)
-- Description: Ranged attack. Additional Effect: Stun.
-- Source: LSB ee1f794 scripts/actions/mobskills/daze.lua (adapted to DSP API)
-- LSB fTP ~5.0-6.0; DSP MobRangedMove uses fixed dmgmod (mid 5.5).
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
    local accmod = 1.5;
    local dmgmod = 5.5;
    local info = MobRangedMove(mob,target,skill,numhits,accmod,dmgmod,TP_DMG_VARIES);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_RANGED,MOBPARAM_PIERCE,info.hitslanded);

    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_STUN, 1, 0, 4);

    target:delHP(dmg);
    return dmg;
end;
