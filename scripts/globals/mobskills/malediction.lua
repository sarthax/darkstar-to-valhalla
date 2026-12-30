---------------------------------------------
--  Malediction
--
--  Family: Skeletons (Velionis)
--  Description: Steals HP of surrounding targets.
--  Type: Magical (no element)
--  Notes: LSB ee1f794 id 1795; base getMainLvl() * fTP 4.0, wipe shadows, HP drain.
--         Element NONE (not Dark).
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
    local info = MobMagicalMove(mob, target, skill, mob:getMainLvl() * 4, ELE_NONE, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_NONE, MOBPARAM_WIPE_SHADOWS);
    skill:setMsg(MobPhysicalDrainMove(mob, target, skill, MOBDRAIN_HP, dmg));
    return dmg;
end;
