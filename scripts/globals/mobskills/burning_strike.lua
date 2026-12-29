---------------------------------------------
-- Burning Strike
-- Family: Avatar (Ifrit)
-- Source: DSP scripts/globals/abilities/pets/burning_strike.lua + LSB ee1f794 pets (adapted to mobskill API)
-- Hybrid Physical/Magical(Fire): physical hit, then Fire resist + magical bonuses (LSB hybridSkill).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 1;
    local accmod = 1;
    local dmgmod = 2.75;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);

    -- Fire magical hybrid portion (DSP pet burning_strike / LSB hybridSkillElement FIRE)
    local resist = applyPlayerResistance(mob,-1,target,mob:getStat(MOD_INT)-target:getStat(MOD_INT),ELEMENTAL_MAGIC_SKILL, ELE_FIRE);
    info.dmg = info.dmg * resist;
    info.dmg = mobAddBonuses(mob, nil, target, info.dmg, ELE_FIRE);

    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_BLUNT,info.hitslanded);
    target:delHP(dmg);
    return dmg;
end;
