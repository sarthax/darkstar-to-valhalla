---------------------------------------------
-- Efflorescent Foetor
-- Family: Euvhi — Blind + Silence.
-- Source: LSB ee1f794 scripts/actions/mobskills/efflorescent_foetor.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    MobStatusEffectMove(mob, target, EFFECT_BLINDNESS, 100, 0, math.random(10, 30));
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_SILENCE, 1, 0, math.random(10, 30)));
    return EFFECT_BLINDNESS;
end;
