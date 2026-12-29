---------------------------------------------
-- Frozen Mist
-- Family: Ruszor
-- Description: AoE Ice damage + Terror. Physical-absorb aura (anim 1).
-- Source: LSB ee1f794 scripts/actions/mobskills/frozen_mist.lua (adapted to DSP API)
--
-- LSB uses stoneskin with subType=1 (physical-only absorb). Valhalla stoneskin is
-- all-damage, so use PHYSICAL_SHIELD power>=2 (MOD_PHYS_ABSORB) instead.
-- Ice elemental absorb (LSB ruszor mixin path) set directly via MOD_ICE_ABSORB.
-- Base damage: getMainLvl()+2, fTP 1.5
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    MobStatusEffectMove(mob, target, EFFECT_TERROR, 1, 0, 30);

    local dmgmod = 1.5;
    local info = MobMagicalMove(mob,target,skill,mob:getMainLvl() + 2,ELE_ICE,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_ICE,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);

    mob:AnimationSub(1);
    mob:delStatusEffect(EFFECT_MAGIC_SHIELD);
    mob:delStatusEffect(EFFECT_PHYSICAL_SHIELD);
    -- power >= 2 => PHYS_ABSORB 100% (physical-only), matching LSB stoneskin subType 1
    mob:addStatusEffectEx(EFFECT_PHYSICAL_SHIELD, 0, 2, 0, 180);
    mob:setMod(MOD_ICE_ABSORB, 100);
    mob:setMod(MOD_WATER_ABSORB, 0);

    return dmg;
end;
