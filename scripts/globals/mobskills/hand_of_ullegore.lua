---------------------------------------------
-- Hand of Ullegore (Ullegore/Mumor, Mumor's Encore) -- mobskill row in sql/slices/sunbreeze-mumors-encore
-- anim 190. Effect not captured; plain damage placeholder.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");

function onMobSkillCheck(target, mob, skill)
    return 0
end;

function onMobWeaponSkill(target, mob, skill)
    local dmg = math.random(1500, 3000)
    dmg = MobFinalAdjustments(dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_BLUNT, MOBPARAM_1_SHADOW)
    return dmg
end;
