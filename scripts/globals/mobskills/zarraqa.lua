---------------------------------------------
--  Zarraqa
--
--  Description: Deals Fire damage to a single target.
--  Type: Magical
--  Utsusemi/Blink absorb: Ignores shadows
--  Range: Single target
--  Notes: Used by Troll RNGs as their standard ranged attack.
--  Ported from LSB ee1f794 scripts/actions/mobskills/zarraqa.lua (DSP MOD/mobskill API).
---------------------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");

---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    -- LSB ee1f794: baseDamage = getMainLvl()+2, fTP 2.0 (DSP: damage arg + dmgmod).
    local dmgmod = 2.0;
    local info = MobMagicalMove(mob,target,skill,mob:getMainLvl()+2,ELE_FIRE,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_FIRE,MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    return dmg;
end;
