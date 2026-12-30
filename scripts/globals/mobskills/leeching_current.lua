---------------------------------------------
--  Leeching Current
--
--  Family: Orobons
--  Description: Non-elemental damage split among targets in range; drains HP.
--  Type: Magical
--  Notes: LSB ee1f794. Base from localVar "leechingCurrent" or 1000;
--         divided by getTotalTargets(). Element NONE in LSB (TODO there).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local base = mob:getLocalVar("leechingCurrent");
    if (base == 0) then
        base = 1000;
    end

    local dmgmod = 1;
    local info = MobMagicalMove(mob, target, skill, base / skill:getTotalTargets(), ELE_NONE, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_NONE, MOBPARAM_WIPE_SHADOWS);

    skill:setMsg(MobPhysicalDrainMove(mob, target, skill, MOBDRAIN_HP, dmg));
    return dmg;
end;
