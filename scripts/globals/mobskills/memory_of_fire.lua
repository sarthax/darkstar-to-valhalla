---------------------------------------------
--  Memory Of Fire
--
--  Family: Weeper (Promyvion)
--  Description: Deals AoE Fire damage.
--  Type: Magical (Fire)
--  Notes: LSB ee1f794; base (getMainLvl()+2)*fTP 3.0, wipe shadows.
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
    local info = MobMagicalMove(mob, target, skill, (mob:getMainLvl() + 2) * 3, ELE_FIRE, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_FIRE, MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);
    return dmg;
end;
