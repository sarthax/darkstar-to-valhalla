---------------------------------------------
-- Demoralizing Roar
-- Family: Wivre
-- Description: AoE Attack Down (-50%). Retail: only from beside the mob.
-- Source: LSB ee1f794 scripts/actions/mobskills/demoralizing_roar.lua (adapted to DSP API)
-- LSB isBeside(mob, 64) => facingDiff in (32, 96): reject front ±32 or behind ±32.
-- DSP isFacing(angle) uses angle/2; isBehind(angle) uses ±angle from 128.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    -- Reject within 32 of front (isFacing 64 → half=32) or within 32 of behind.
    if (mob:isFacing(target, 64) or target:isBehind(mob, 32)) then
        return 1;
    end
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    -- LSB TP-scales duration 30-150s; midpoint 90. Power 50% (DSP percent scale).
    local typeEffect = EFFECT_ATTACK_DOWN;
    skill:setMsg(MobStatusEffectMove(mob, target, typeEffect, 50, 0, 90));
    return typeEffect;
end;
