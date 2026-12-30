---------------------------------------------
--  Bane
--
--  Description: Inflicts an extremely strong curse (Bane) on targets in an AoE.
--  Type: Enfeebling
--  Utsusemi/Blink absorb: Wipes shadows
--  Range: 15' radial
--  Notes: LSB ee1f794; power 65, duration 600s.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_BANE, 65, 0, 600));
    return EFFECT_BANE;
end;
