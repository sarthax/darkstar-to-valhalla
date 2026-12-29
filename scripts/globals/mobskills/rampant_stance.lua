---------------------------------------------
-- Rampant Stance
-- Family: Monoceros — physical AoE + Stun.
-- Source: LSB ee1f794 scripts/actions/mobskills/rampant_stance.lua (adapted to DSP API)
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
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_BLUNT,info.hitslanded);
    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_STUN, 1, 0, 5);
    target:delHP(dmg);
    return dmg;
end;
