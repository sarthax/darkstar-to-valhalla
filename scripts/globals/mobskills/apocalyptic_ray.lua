---------------------------------------------
--  Apocalyptic Ray
--
--  Description: Inflicts Doom (not a gaze — facing away does not help).
--  Type: Magical (Dark)
--  Notes: LSB ee1f794; used by Eldertaur / Bukhis / Khalkotaur lists.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_DOOM, 10, 3, 30));
    return EFFECT_DOOM;
end;
