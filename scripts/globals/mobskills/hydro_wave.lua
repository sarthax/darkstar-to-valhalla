---------------------------------------------
-- Hydro Wave
-- Family: Ruszor
-- Description: AoE Water damage. Magical-absorb aura (anim 2).
-- Source: LSB ee1f794 scripts/actions/mobskills/hydro_wave.lua (adapted to DSP API)
--
-- LSB uses stoneskin with subType=2 (magical/breath absorb) + ruszor mixin water absorb.
-- Valhalla stoneskin is all-damage, so use MAGIC_SHIELD power>=2 (MOD_MAGIC_ABSORB)
-- and set MOD_WATER_ABSORB directly. Unequip random slot omitted (no helper).
-- Base damage: getMainLvl()+2, fTP 2.5
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = 2.5;
    local info = MobMagicalMove(mob,target,skill,mob:getMainLvl() + 2,ELE_WATER,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_WATER,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);

    mob:AnimationSub(2);
    mob:delStatusEffect(EFFECT_PHYSICAL_SHIELD);
    mob:delStatusEffect(EFFECT_MAGIC_SHIELD);
    -- power >= 2 => MAGIC_ABSORB 100% (magical), matching LSB stoneskin subType 2
    mob:addStatusEffectEx(EFFECT_MAGIC_SHIELD, 0, 2, 0, 180);
    mob:setMod(MOD_WATER_ABSORB, 100);
    mob:setMod(MOD_ICE_ABSORB, 0);

    return dmg;
end;
