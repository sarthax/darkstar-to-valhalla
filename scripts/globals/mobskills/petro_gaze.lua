---------------------------------------------
--  Petro Gaze
--
--  Description: Petrifies opponents with a gaze attack.
--  Type: Gaze
--  Utsusemi/Blink absorb: Ignores shadows
--  Range: Frontal cone (LSB ee1f794 id 439, distance 10)
--  Notes: Used by Amun (Abyssea) and other hecteyes-family NMs.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local typeEffect = EFFECT_PETRIFICATION;
    skill:setMsg(MobGazeMove(mob, target, typeEffect, 1, 0, 25));
    return typeEffect;
end;
