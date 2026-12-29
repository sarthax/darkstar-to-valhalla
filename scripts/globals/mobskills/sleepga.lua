---------------------------------------------
-- Sleepga
-- Family: Avatar (Shiva)
-- Source: LSB ee1f794 scripts/actions/mobskills/sleepga.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local typeEffect = EFFECT_SLEEP_I;
    skill:setMsg(MobStatusEffectMove(mob, target, typeEffect, 1, 0, 90));
    return typeEffect;
end;
