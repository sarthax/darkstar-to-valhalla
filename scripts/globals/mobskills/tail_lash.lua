---------------------------------------------
-- Tail Lash
-- Family: Amphiptere
-- Description: Physical damage from behind. Additional Effect: Amnesia.
-- Source: LSB ee1f794 scripts/actions/mobskills/tail_lash.lua (adapted to DSP API)
-- Shadows: LSB NUMSHADOWS_3
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    if (not target:isBehind(mob, 48)) then
        return 1;
    end
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 1;
    local accmod = 1;
    local dmgmod = 3.0;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_SLASH,MOBPARAM_3_SHADOW);

    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_AMNESIA, 1, 0, 60);

    target:delHP(dmg);
    return dmg;
end;
