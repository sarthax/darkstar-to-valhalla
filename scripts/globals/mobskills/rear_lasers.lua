---------------------------------------------
--  Rear Lasers
--
--  Family: Biotechnological Weapons (Omega / Proto-Omega)
--  Description: Fires aft lasers; additional effect Petrification.
--  Type: Magical / Status
--  Notes: LSB ee1f794 id 1539. Only used when target is behind the mob.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    if (target:isBehind(mob, 48) == true) then
        return 0;
    end
    return 1;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_PETRIFICATION, 1, 0, 30));
    return EFFECT_PETRIFICATION;
end;
