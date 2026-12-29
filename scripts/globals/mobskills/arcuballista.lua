---------------------------------------------
-- Arcuballista
-- Family: Automaton (Sharpshot)
-- Description: Ranged attack. Damage varies with TP.
-- Source: LSB ee1f794 scripts/actions/mobskills/arcuballista.lua (adapted to DSP API)
-- LSB fTP ~2.5-4.0; DSP MobRangedMove uses fixed dmgmod (mid 3.0).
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
    local dmgmod = 3.0;
    local info = MobRangedMove(mob,target,skill,numhits,accmod,dmgmod,TP_DMG_VARIES);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_RANGED,MOBPARAM_PIERCE,info.hitslanded);
    target:delHP(dmg);
    return dmg;
end;
