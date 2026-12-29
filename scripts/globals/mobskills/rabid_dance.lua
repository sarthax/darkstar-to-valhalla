---------------------------------------------
-- Rabid Dance
-- Family: Buffalo
-- Description: Enhances evasion.
-- Source: LSB ee1f794 scripts/actions/mobskills/rabid_dance.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local typeEffect = EFFECT_EVASION_BOOST;
    skill:setMsg(MobBuffMove(mob, typeEffect, 20, 0, 60));
    return typeEffect;
end;
