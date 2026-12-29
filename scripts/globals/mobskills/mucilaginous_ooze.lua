---------------------------------------------
--  Mucilaginous Ooze
--
--  Description: Inflicts Encumbrance (all slots) for 60 seconds.
--  Type: Enfeebling
--  Notes: No LSB script at ee1f794; list comment on Lentor (skill 2186)
--         says "60 seconds of encumbrance". Pattern matches keraunos_quill /
--         typhoean_rage (cosmetic encumbrance — engine does not lock slots).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_ENCUMBRANCE_I, 0xFFFF, 0, 60));
    return EFFECT_ENCUMBRANCE_I;
end;
