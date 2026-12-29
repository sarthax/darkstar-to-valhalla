---------------------------------------------
-- Nox Blast
-- Family: Gnole
-- Description: Conal Dark magical damage. Additional Effect: TP reset.
-- Notes: Standing only (AnimationSub ~= 0), matching asuran_claws.lua.
-- Source: LSB ee1f794 scripts/actions/mobskills/nox_blast.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/msg");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    -- animationSub 1 = standing, animationSub 0 = all fours
    if (mob:AnimationSub() == 0) then
        return 1;
    end
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = 1;
    local info = MobMagicalMove(mob,target,skill,(mob:getMainLvl()+2)*3,ELE_DARK,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_DARK,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);
    target:setTP(0);
    return dmg;
end;
