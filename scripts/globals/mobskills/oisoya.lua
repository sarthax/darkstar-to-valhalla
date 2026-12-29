---------------------------------------------
-- Oisoya
-- Family: Humanoid (Tenzen) ranged WS — bow mode only.
-- Source: LSB ee1f794 scripts/actions/mobskills/oisoya.lua (adapted to DSP API)
-- LSB also gates on [Tenzen]ShouldOisoya localVar (mob script); AnimationSub 5/6 retained.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    if ((mob:AnimationSub() == 5 or mob:AnimationSub() == 6) and mob:getLocalVar("[Tenzen]ShouldOisoya") == 1) then
        return 0;
    end
    return 1;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 1;
    local accmod = 1;
    local dmgmod = 5.5;
    local info = MobRangedMove(mob,target,skill,numhits,accmod,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_RANGED,MOBPARAM_PIERCE,info.hitslanded);
    target:delHP(dmg);
    return dmg;
end;
