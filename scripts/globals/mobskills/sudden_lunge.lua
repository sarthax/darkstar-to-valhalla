---------------------------------------------
-- Sudden Lunge
-- Family: Ladybug
-- Description: Deals physical damage to a single target. Additional effect: Stun.
-- Notes: Reduces Ladybug's HP by 5%-15% whether it hits or not.
-- Source: LSB ee1f794 scripts/actions/mobskills/sudden_lunge.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 1;
    local accmod = 1;
    local dmgmod = 1.5;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_BLUNT,MOBPARAM_IGNORE_SHADOWS);

    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_STUN, 1, 0, 4);

    target:delHP(dmg);

    -- LSB onMobSkillFinalize: self HP cost 5-15% of current HP
    local currentHP = mob:getHP();
    local newHP = currentHP - math.floor(currentHP * (math.random(5, 15) / 100));
    if (newHP < 1) then
        newHP = 1;
    end
    mob:setHP(newHP);

    return dmg;
end;
