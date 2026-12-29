---------------------------------------------
-- Wrath of Zeus
-- Family: Monoceros / Dark Ixion
-- Source: LSB ee1f794 scripts/actions/mobskills/wrath_of_zeus.lua (adapted to DSP API)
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
    local info = MobMagicalMove(mob,target,skill,(mob:getMainLvl()+2)*4.5,ELE_THUNDER,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_THUNDER,MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    -- LSB calculateDuration(TP, 30, 90): 30s at 1000 TP → 90s at 3000 TP
    local tp = skill:getTP();
    local duration = 30 + 30 * (tp - 1000) / 1000;
    if (duration < 30) then duration = 30; end
    if (duration > 90) then duration = 90; end
    MobStatusEffectMove(mob, target, EFFECT_SILENCE, 1, 0, duration);
    return dmg;
end;
