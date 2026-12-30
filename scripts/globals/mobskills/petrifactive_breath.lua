---------------------------------------------
-- Petrifactive Breath
-- Description: Petrifies a single target.
-- Source: LSB ee1f794 scripts/actions/mobskills/petrifactive_breath.lua (adapted to DSP API)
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
    skill:setMsg(MobStatusEffectMove(mob, target, typeEffect, 1, 0, 60));
    return typeEffect;
end;
