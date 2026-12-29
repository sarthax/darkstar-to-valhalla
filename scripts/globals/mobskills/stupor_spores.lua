---------------------------------------------
-- Stupor Spores
-- Family: Euvhi — Magical damage + Sleep.
-- Source: LSB ee1f794 scripts/actions/mobskills/stupor_spores.lua (adapted to DSP API)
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
    local info = MobMagicalMove(mob,target,skill,mob:getMainLvl()+2,ELE_DARK,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_DARK,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);
    MobStatusEffectMove(mob, target, EFFECT_SLEEP_I, 1, 0, math.random(15, 60));
    return dmg;
end;
