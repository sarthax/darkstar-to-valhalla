---------------------------------------------
--  Stifling Tantara
--
--  Family: Imp
--  Description: Physical damage in range; additional effect Silence.
--  Notes: LSB ee1f794. Not used if horn broken (AnimationSub 1, family 165).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    if (mob:AnimationSub() == 1 and mob:getFamily() == 165) then
        return 1;
    end
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 1;
    local accmod = 1;
    local dmgmod = 3.0;
    local info = MobPhysicalMove(mob, target, skill, numhits, accmod, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_SLASH, MOBPARAM_WIPE_SHADOWS);

    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_SILENCE, 1, 0, 60);

    target:delHP(dmg);
    return dmg;
end;
