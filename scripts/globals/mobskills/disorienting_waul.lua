---------------------------------------------
--  Disorienting Waul
--
--  Family: Tiger NMs (Megantereon / Rakshas / Yaguarogui) — not generic list 242
--  Description: Inflicts Amnesia on targets in an area of effect.
--  Type: Enfeebling
--  Utsusemi/Blink absorb: Ignores shadows
--  Notes: LSB ee1f794 id 2207 (anim 1606, caster sphere r8, ready 2000).
--         Amnesia power 35 duration 60. LSB also passes subPower 80
--         (Ecphoria Ring resist); DSP MobStatusEffectMove has no subPower arg.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_AMNESIA, 35, 0, 60));
    return EFFECT_AMNESIA;
end;
