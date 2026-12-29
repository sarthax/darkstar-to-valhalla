---------------------------------------------
-- Rock Throw
-- Family: Avatar (Titan)
-- Source: LSB ee1f794 scripts/actions/mobskills/rock_throw.lua (adapted to DSP API)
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
    local dmgmod = 3.5;
    local info = MobRangedMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_RANGED,MOBPARAM_SLASH,info.hitslanded);
    -- LSB Slow power 3000/10000 ≈ 307 on DSP /1024 scale; tick 3.
    -- Apply only when the ranged hit lands (LSB processDamage gate).
    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_SLOW, 307, 3, 120);
    target:delHP(dmg);
    return dmg;
end;
