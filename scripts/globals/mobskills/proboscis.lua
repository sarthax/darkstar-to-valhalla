---------------------------------------------
-- Proboscis
-- Family: Wamoura
-- Description: Drains MP and dispels one beneficial status from targets in front.
-- Source: LSB ee1f794 scripts/actions/mobskills/proboscis.lua (adapted to DSP API)
-- Element: NONE (not dark).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = 1;
    local info = MobMagicalMove(mob,target,skill,(mob:getMainLvl()-2)*4,ELE_NONE,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_NONE,MOBPARAM_IGNORE_SHADOWS);

    skill:setMsg(MobDrainMove(mob, target, MOBDRAIN_MP, dmg));
    target:dispelStatusEffect();

    return dmg;
end;
