---------------------------------------------
--  Crippling Slam
--
--  Family: Wivre
--  Description: Severe frontal physical damage; additional effect Paralysis.
--  Type: Physical (Slashing)
--  Notes: LSB ee1f794 fTP 4.0, para power 50, duration TP 30–90.
--         Frontal check: mob:isFacing(target) (LSB target:isInfront(mob)).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    if (mob:isFacing(target)) then
        return 0;
    end
    return 1;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 1;
    local accmod = 1;
    local dmgmod = 4.0;
    local info = MobPhysicalMove(mob, target, skill, numhits, accmod, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_SLASH, MOBPARAM_WIPE_SHADOWS);

    -- LSB: 30 + 60*(TP-1000)/2000, clamp 30-90
    local duration = 30 + 60 * (skill:getTP() - 1000) / 2000;
    if (duration < 30) then duration = 30; end
    if (duration > 90) then duration = 90; end
    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_PARALYSIS, 50, 0, duration);

    target:delHP(dmg);
    return dmg;
end;
