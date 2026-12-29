---------------------------------------------
-- Erratic Flutter
-- Family: Wamoura
-- Description: Fire magical damage + self Haste.
-- Source: LSB ee1f794 scripts/actions/mobskills/erratic_flutter.lua (adapted to DSP API)
-- LSB Haste power 4500 (=45% on 10000 scale) -> DSP 1024-scale: floor(4500/10000*1024)=460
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
    local info = MobMagicalMove(mob,target,skill,(mob:getMainLvl()+2)*2.75,ELE_FIRE,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_FIRE,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);

    MobBuffMove(mob, EFFECT_HASTE, 460, 0, 180);

    return dmg;
end;
