---------------------------------------------
-- Morning Glory
-- Family: Euvhi — Physical AoE. Closed flower only.
-- Source: LSB ee1f794 scripts/actions/mobskills/morning_glory.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    -- LSB: animation sub bit 0x02 = open flower — skip when open
    if (bit.band(mob:AnimationSub(), 0x02) == 0x02) then
        return 1;
    end
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 1;
    local accmod = 1;
    local dmgmod = 1.0;
    local info = MobPhysicalMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_PIERCE,MOBPARAM_3_SHADOW);
    target:delHP(dmg);
    return dmg;
end;
