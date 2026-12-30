---------------------------------------------
--  Frenzy Pollen
--
--  Family: Chasmic Hornet (Abyssea – La Theine NM list 814 only)
--  Description: Grants the user Hundred Fists.
--  Type: Enhancing (self)
--  Utsusemi/Blink absorb: N/A
--  Notes: LSB ee1f794 id 1847 (anim 79, self). Duration 20s per LSB
--         monipulator capture comment; JP wiki suggests <10s for mobs.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(MobBuffMove(mob, EFFECT_HUNDRED_FISTS, 1, 0, 20));
    return EFFECT_HUNDRED_FISTS;
end;
