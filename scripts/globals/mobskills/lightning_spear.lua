---------------------------------------------
-- Lightning Spear
-- Family: Monoceros / Karkadann
-- Source: LSB ee1f794 scripts/actions/mobskills/lightning_spear.lua (adapted to DSP API)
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
    local info = MobMagicalMove(mob,target,skill,(mob:getMainLvl()+2)*20,ELE_THUNDER,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_THUNDER,MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    -- LSB duration via TP; use 60s midpoint
    MobStatusEffectMove(mob, target, EFFECT_AMNESIA, 1, 0, 60);
    return dmg;
end;
