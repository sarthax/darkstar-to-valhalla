---------------------------------------------
-- Ullegore's Dullness (Ullegore/Mumor, Mumor's Encore) -- mobskill row in sql/slices/sunbreeze-mumors-encore
-- anim 250, capture msg 787: TP -> 0. Placeholder numbers only.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

function onMobSkillCheck(target, mob, skill)
    return 0
end;

function onMobWeaponSkill(target, mob, skill)
    target:setTP(0)
    skill:setMsg(msgBasic.USES)
    return 0
end;
