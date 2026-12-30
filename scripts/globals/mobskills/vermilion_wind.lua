---------------------------------------------
--  Vermilion Wind
--
--  Family: Amphiptere (Amhuluk)
--  Description: Powerful AoE Wind magical damage. Knockback from SQL.
--  Notes: LSB ee1f794 SQL (anim 1836, caster sphere r14, ready 2000, kb 7).
--         Wiki: usually 1500–2500 damage; no additional status listed.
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
    local info = MobMagicalMove(mob,target,skill,mob:getWeaponDmg()*5,ELE_WIND,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_WIND,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);
    return dmg;
end;
