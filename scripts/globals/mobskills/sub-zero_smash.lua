---------------------------------------------
-- Sub-Zero Smash
-- Family: Ruszor
-- Description: Physical blunt damage. Additional Effect: Paralysis.
-- Notes: Preferred when target is behind the mob.
-- Source: LSB ee1f794 scripts/actions/mobskills/sub-zero_smash.lua (adapted to DSP API)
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
    local dmgmod = 1.0;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_BLUNT,MOBPARAM_IGNORE_SHADOWS);

    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_PARALYSIS, 10, 0, 100);

    target:delHP(dmg);
    return dmg;
end;
