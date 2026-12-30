---------------------------------------------
-- Floral Bouquet
-- Family: Rafflesia
-- Description: Sleeps enemies in range.
-- Source: LSB ee1f794 scripts/actions/mobskills/floral_bouquet.lua (adapted to DSP API)
-- Omitted: charm/engage nearby vermin allies (needs ecosystem+allegiance pathing not fully
-- mirrored here); hostile sleep path retained.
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
    skill:setMsg(MobStatusEffectMove(mob, target, typeEffect, 1, 0, 30));
    return typeEffect;
end;
