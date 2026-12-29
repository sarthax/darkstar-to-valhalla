---------------------------------------------
-- Ecliptic Howl
-- Family: Avatar (Fenrir)
-- Source: DSP scripts/globals/abilities/pets/ecliptic_howl.lua + LSB ee1f794 pets (adapted to mobskill API)
-- Note: mob duration fixed at 180s (no summoner skill bonus).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local duration = 180;
    local moon = VanadielMoonPhase();
    local buffvalue = 1;

    if (moon > 90) then
        buffvalue = 25;
    elseif (moon > 75) then
        buffvalue = 21;
    elseif (moon > 60) then
        buffvalue = 17;
    elseif (moon > 40) then
        buffvalue = 13;
    elseif (moon > 25) then
        buffvalue = 9;
    elseif (moon > 10) then
        buffvalue = 5;
    end

    target:delStatusEffect(EFFECT_ACCURACY_BOOST);
    target:delStatusEffect(EFFECT_EVASION_BOOST);
    target:addStatusEffect(EFFECT_ACCURACY_BOOST,buffvalue,0,duration);
    target:addStatusEffect(EFFECT_EVASION_BOOST,25-buffvalue,0,duration);

    skill:setMsg(msgBasic.BUFF);
    return 0;
end;
