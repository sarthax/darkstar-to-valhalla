---------------------------------------------
-- Drain Whip
-- Family: Morbol
-- Description: Drains HP, MP, or TP from the target.
-- Source: LSB ee1f794 scripts/actions/mobskills/drain_whip.lua (adapted to DSP API)
-- Base damage: getMainLvl()+2, fTP 3.0
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/msg");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local drainType = math.random(0, 2); -- MOBDRAIN_HP/MP/TP
    local dmgmod = 3.0;
    local info = MobMagicalMove(mob,target,skill,mob:getMainLvl() + 2,0,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_NONE,MOBPARAM_IGNORE_SHADOWS);

    skill:setMsg(MobDrainMove(mob, target, drainType, dmg));

    return dmg;
end;
