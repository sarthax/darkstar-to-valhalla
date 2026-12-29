---------------------------------------------
-- Noisome Powder
-- Family: Ladybug
-- Description: Reduces attack of targets in area of effect.
-- Notes: Daytime only (VanadielHour 6-18), matching SQL comment and LSB.
-- Source: LSB ee1f794 scripts/actions/mobskills/noisome_powder.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    local currentTime = VanadielHour();
    if (currentTime >= 6 and currentTime <= 18) then
        return 0;
    end
    return 1;
end;

function onMobWeaponSkill(target, mob, skill)
    local typeEffect = EFFECT_ATTACK_DOWN;
    -- LSB power 40 (40% attack down), duration 120
    skill:setMsg(MobStatusEffectMove(mob, target, typeEffect, 40, 0, 120));
    return typeEffect;
end;
