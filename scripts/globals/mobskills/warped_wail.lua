---------------------------------------------
--  Warped Wail
--
--  Family: Amphipteres
--  Description: Wind magical damage; Max HP Down + Max MP Down.
--  Notes: LSB ee1f794; base getMainLvl()+2, fTP 3.0; HP/MP down power 50 / 300s (LSB TODO).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = 1;
    local info = MobMagicalMove(mob, target, skill, (mob:getMainLvl() + 2) * 3.0, ELE_WIND, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_WIND, MOBPARAM_WIPE_SHADOWS);

    MobStatusEffectMove(mob, target, EFFECT_MAX_HP_DOWN, 50, 0, 300);
    MobStatusEffectMove(mob, target, EFFECT_MAX_MP_DOWN, 50, 0, 300);

    target:delHP(dmg);
    return dmg;
end;
