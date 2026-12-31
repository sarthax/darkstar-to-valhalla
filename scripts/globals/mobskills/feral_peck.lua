-----------------------------------
-- Feral Peck
-- Ported from LandSandBoat.
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

-----------------------------------

function onMobSkillCheck(target, mob, skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmg = MobFinalAdjustments(math.floor(target:getHP() * 0.9), mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_PIERCE, MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    return dmg;
end;
