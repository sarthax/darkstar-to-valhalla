---------------------------------------------
-- Firesday Night Fever (Ullegore/Mumor, Mumor's Encore) -- mobskill row in sql/slices/sunbreeze-mumors-encore
-- anim 2542. Capture 473: Mumor uses it once as the Elvaan form starts, "uses" message only, no damage.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");

function onMobSkillCheck(target, mob, skill)
    return 0
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(msgBasic.USES)
    return 0
end;
