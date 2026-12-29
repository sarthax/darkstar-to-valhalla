---------------------------------------------
-- Slowga
-- Family: Avatar (Leviathan)
-- Source: DSP scripts/globals/abilities/pets/slowga.lua + LSB ee1f794 pets (adapted to mobskill API)
-- Note: mob duration fixed at 180s (no summoner mod bonus).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local typeEffect = EFFECT_SLOW;
    skill:setMsg(MobStatusEffectMove(mob, target, typeEffect, 300, 0, 180));
    return typeEffect;
end;
