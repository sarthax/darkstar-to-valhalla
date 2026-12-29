---------------------------------------------
-- Frozen Mist
-- Family: Ruszor
-- Description: AoE Ice damage + Terror. Sets ice-absorb aura (anim 1 + stoneskin).
-- Source: LSB ee1f794 scripts/actions/mobskills/frozen_mist.lua (adapted to DSP API)
-- Omitted: LSB setFinalAnimationSub / special stoneskin subtype table form.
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
    local info = MobMagicalMove(mob,target,skill,mob:getWeaponDmg() * 3,ELE_ICE,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_ICE,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);

    -- Ruszor mixin: AnimationSub 1 + stoneskin => ice absorb
    mob:AnimationSub(1);
    mob:delStatusEffect(EFFECT_STONESKIN);
    MobBuffMove(mob, EFFECT_STONESKIN, 1500, 0, 180);

    return dmg;
end;
