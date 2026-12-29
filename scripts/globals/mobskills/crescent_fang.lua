---------------------------------------------
-- Crescent Fang
-- Family: Avatar (Fenrir)
-- Source: LSB ee1f794 scripts/actions/mobskills/crescent_fang.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 2;
    local accmod = 1;
    local dmgmod = 2.5;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_PIERCE,info.hitslanded);

    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_PARALYSIS, 50, 0, 90);
    target:delHP(dmg);
    return dmg;
end;
