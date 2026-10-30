---------------------------------------------
-- Substitute (Ullegore/Mumor, Mumor's Encore) -- mobskill row in sql/slices/sunbreeze-mumors-encore
-- anim 439. Effect not captured (wiki: swaps hate); no-op placeholder.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

function onMobSkillCheck(target, mob, skill)
    return 0
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(msgBasic.USES)
    return 0
end;
