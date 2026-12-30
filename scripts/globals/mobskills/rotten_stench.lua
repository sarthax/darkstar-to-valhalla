---------------------------------------------
-- Rotten Stench
-- Family: Rafflesia
-- Description: Lowers physical and magic accuracy.
-- Source: LSB ee1f794 scripts/actions/mobskills/rotten_stench.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local power = 50;
    local duration = 120; -- LSB TP-scales 90-150; midpoint
    MobStatusEffectMove(mob, target, EFFECT_ACCURACY_DOWN, power, 0, duration);
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_MAGIC_ACC_DOWN, power, 0, duration));
    return EFFECT_ACCURACY_DOWN;
end;
