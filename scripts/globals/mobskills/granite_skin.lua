---------------------------------------------
-- Granite Skin
-- Family: Wivre
-- Description: Defense boost; subpower used as frontal nullify angle (LSB 90).
-- Source: LSB ee1f794 scripts/actions/mobskills/granite_skin.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    -- LSB TP-scales duration 60-120; midpoint 90.
    local typeEffect = EFFECT_DEFENSE_BOOST;
    skill:setMsg(MobBuffMove(mob, typeEffect, 0, 0, 90));
    local effect = mob:getStatusEffect(typeEffect);
    if (effect ~= nil) then
        effect:setSubPower(90);
    end
    return typeEffect;
end;
