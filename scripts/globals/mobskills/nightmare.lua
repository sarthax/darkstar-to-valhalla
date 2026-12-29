---------------------------------------------
-- Nightmare
-- Family: Avatar (Diabolos NM) — Sleep + Bio.
-- Source: LSB ee1f794 scripts/actions/mobskills/nightmare.lua (adapted to DSP API)
-- LSB unbreakable sleep tier>1 and special Bio wake flags need engine support — omitted.
-- Bio power = floor(mainLvl/2), duration 90 (LSB NM values).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local bioPower = math.floor(mob:getMainLvl() / 2);
    local duration = 90;
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_SLEEP_I, 1, 0, duration));
    target:delStatusEffectSilent(EFFECT_DIA);
    target:delStatusEffectSilent(EFFECT_BIO);
    target:addStatusEffect(EFFECT_BIO, bioPower, 3, duration, 0, 10); -- LSB Bio subPower 10
    return EFFECT_SLEEP_I;
end;
