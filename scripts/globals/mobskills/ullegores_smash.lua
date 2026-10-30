---------------------------------------------
-- Ullegore's Smash (Ullegore/Mumor, Mumor's Encore) -- mobskill row in sql/slices/sunbreeze-mumors-encore
-- anim 253. Capture damage on Mumor 5040/6520/7400; flat placeholder below.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");

function onMobSkillCheck(target, mob, skill)
    return 0
end;

function onMobWeaponSkill(target, mob, skill)
    local dmg = math.random(5000, 7500)
    dmg = MobFinalAdjustments(dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_BLUNT, MOBPARAM_1_SHADOW)
    return dmg
end;
