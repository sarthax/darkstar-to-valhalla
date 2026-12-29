---------------------------------------------
-- Remove Paralysis
-- Family: Pet Wyvern (mob skill list 193)
-- Description: Removes Paralysis from target.
-- Source: LSB ee1f794 (adapted to DSP API; msg ids match pets/remove_*.lua)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    if (target:delStatusEffect(EFFECT_PARALYSIS)) then
        skill:setMsg(123);
    else
        skill:setMsg(156);
    end
    return EFFECT_PARALYSIS;
end;
