---------------------------------------------
--  Choke Breath
--
--  Family: Hippogryph / Alkonost
--  Description: Sonic/physical damage in a frontal cone. Additional effect: Paralysis, Silence.
--  Type: Physical (Slashing)
--  Utsusemi/Blink absorb: 3 shadows
--  Notes: LSB ee1f794 id 579 (anim 913, frontal cone 7). Para power 25 / Silence 1, 30s.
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
    local dmgmod = 1;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_SLASH,info.hitslanded);

    MobStatusEffectMove(mob, target, EFFECT_PARALYSIS, 25, 0, 30);
    MobStatusEffectMove(mob, target, EFFECT_SILENCE, 1, 0, 30);

    target:delHP(dmg);
    return dmg;
end;
