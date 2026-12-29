---------------------------------------------
-- Nepenthean Hum
-- Family: Ladybug
-- Description: Inflicts Amnesia in an area of effect.
-- Notes: Daytime only (VanadielHour 6-18), matching SQL comment and LSB.
-- Source: LSB ee1f794 scripts/actions/mobskills/nepenthean_hum.lua (adapted to DSP API)
-- LSB passes subpower 100 (Ecphoria Ring); DSP MobStatusEffectMove has no subpower arg — omitted.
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
    local typeEffect = EFFECT_AMNESIA;
    skill:setMsg(MobStatusEffectMove(mob, target, typeEffect, 1, 0, 60));
    return typeEffect;
end;
