---------------------------------------------
--  Arbor Storm
--
--  Family: Treant (Siranpa-kamuy / Mielikki)
--  Description: Physical damage in a 10' AoE. Additional effect: Weight (Gravity), Knockback.
--  Type: Physical (Piercing)
--  Utsusemi/Blink absorb: 3 shadows
--  Notes: LSB ee1f794 id 1026 (anim 727, caster sphere r10, knockback 2).
--         fTP 2.0; Weight power 75 duration 60.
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
    local dmgmod = 2;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_PIERCE,info.hitslanded);

    MobStatusEffectMove(mob, target, EFFECT_WEIGHT, 75, 0, 60);

    target:delHP(dmg);
    return dmg;
end;
