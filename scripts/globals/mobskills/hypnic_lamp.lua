---------------------------------------------
-- Hypnic Lamp
-- Family: Orobon
-- Description: Gaze Sleep on targets in range.
-- Notes: Can't use if eyestalks destroyed (AnimationSub ~= 0).
-- Source: LSB ee1f794 scripts/actions/mobskills/hypnic_lamp.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    if (mob:AnimationSub() == 0) then
        return 0;
    end
    return 1;
end;

function onMobWeaponSkill(target, mob, skill)
    -- LSB TP-scales 120-240s; use midpoint 180
    local typeEffect = EFFECT_SLEEP_I;
    skill:setMsg(MobGazeMove(mob, target, typeEffect, 1, 0, 180));
    return typeEffect;
end;
