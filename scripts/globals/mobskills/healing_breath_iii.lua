---------------------------------------------
-- Healing Breath III
-- Family: Pet Wyvern (mob skill list 193)
-- Description: Restores HP for target.
-- Source: LSB ee1f794 scripts/actions/mobskills/healing_breath_iii.lua (adapted to DSP API)
-- LSB: heal ~= maxHP * (63/256) + 60
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/msg");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local heal = math.floor(mob:getMaxHP() * (63 / 256)) + 60;
    skill:setMsg(msgBasic.SELF_HEAL);
    return MobHealMove(target, heal);
end;
