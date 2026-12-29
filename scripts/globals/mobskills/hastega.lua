---------------------------------------------
-- Hastega
-- Family: Avatar (Garuda)
-- Source: DSP scripts/globals/abilities/pets/hastega.lua (power 153) + LSB ee1f794 pets (adapted to mobskill API)
-- Note: mob duration fixed at 180s (no summoner skill bonus). DSP haste scale (153), not LSB 1494.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local typeEffect = EFFECT_HASTE;
    skill:setMsg(MobBuffMove(target, typeEffect, 153, 0, 180));
    return typeEffect;
end;
