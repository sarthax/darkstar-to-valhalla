---------------------------------------------
--  Fantod
--
--  Family: Hippogryph / Alkonost
--  Description: Self boost that quadruples next attack's base weapon damage (LSB Fantod form).
--  Type: Enhancing (Self)
--  Notes: LSB ee1f794 id 580 (anim 914). Power 400 + subPower 1 selects MAIN_DMG_RATING path
--         in scripts/globals/effects/boost.lua (not ATTP).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/msg");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    -- effect, power, tick, duration, subid, subPower
    -- subPower 1 == Fantod base-damage boost (see boost.lua)
    if (mob:addStatusEffect(EFFECT_BOOST, 400, 0, 180, 0, 1)) then
        skill:setMsg(msgBasic.BUFF);
    else
        skill:setMsg(msgBasic.NO_EFFECT);
    end
    return EFFECT_BOOST;
end;
