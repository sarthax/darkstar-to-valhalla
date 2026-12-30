-----------------------------------
-- Bugle Call
-- Description: Calls for reinforcements (Imp Bandsman)
-- Mirrors LandSandBoat scripts/actions/mobskills/bugle_call.lua
-----------------------------------
require("scripts/globals/msg");
-----------------------------------

function onMobSkillCheck(target, mob, skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(msgBasic.NONE);
    return 0;
end;
