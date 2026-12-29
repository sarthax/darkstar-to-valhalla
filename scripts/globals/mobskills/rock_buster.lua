---------------------------------------------
-- Rock Buster
-- Family: Avatar (Titan)
-- Source: DSP scripts/globals/abilities/pets/rock_buster.lua + LSB ee1f794 pets (bind from LSB; adapted to mobskill API)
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
    local dmgmod = 4;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_BLUNT,info.hitslanded);

    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_BIND, 1, 0, 120);
    target:delHP(dmg);
    return dmg;
end;
