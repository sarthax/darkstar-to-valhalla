---------------------------------------------
-- Vile Belch
-- Family: Orobon
-- Description: AoE Silence and Plague. Ignores shadows.
-- Source: LSB ee1f794 scripts/actions/mobskills/vile_belch.lua (adapted to DSP API)
-- LSB TP-scales durations; DSP has no calculateDuration helper — use LSB midpoints.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    -- LSB: plague 15-75s, silence 30-90s via TP; midpoints 45 / 60
    MobStatusEffectMove(mob, target, EFFECT_PLAGUE, 10, 3, 45);
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_SILENCE, 1, 0, 60));
    return EFFECT_PLAGUE;
end;
