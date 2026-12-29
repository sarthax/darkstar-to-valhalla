---------------------------------------------
-- Hydro Wave
-- Family: Ruszor
-- Description: AoE Water damage. Sets water-absorb aura (anim 2 + stoneskin).
-- Source: LSB ee1f794 scripts/actions/mobskills/hydro_wave.lua (adapted to DSP API)
-- Omitted: unequipRandomSlots (no random-slot helper); special stoneskin subtype table.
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
    local info = MobMagicalMove(mob,target,skill,mob:getWeaponDmg() * 3,ELE_WATER,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_WATER,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);

    -- Ruszor mixin: AnimationSub 2 + stoneskin => water absorb
    mob:AnimationSub(2);
    mob:delStatusEffect(EFFECT_STONESKIN);
    MobBuffMove(mob, EFFECT_STONESKIN, 1500, 0, 180);

    return dmg;
end;
