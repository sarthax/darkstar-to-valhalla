---------------------------------------------
-- Boiling Blood
-- Family: Wivre
-- Description: Self Haste + Berserk (+50% ATK / -25% DEF).
-- Source: LSB ee1f794 scripts/actions/mobskills/boiling_blood.lua (adapted to DSP API)
-- EFFECT_BERSERK is hard-coded +25% ATK in DSP; add ATTACK_BOOST +25% to reach +50%.
-- Haste: LSB 2500/10000 -> DSP 256/1024.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    MobBuffMove(mob, EFFECT_HASTE, 256, 0, 180);
    MobBuffMove(mob, EFFECT_BERSERK, 1, 0, 180);
    skill:setMsg(MobBuffMove(mob, EFFECT_ATTACK_BOOST, 25, 0, 180));
    return EFFECT_BERSERK;
end;
