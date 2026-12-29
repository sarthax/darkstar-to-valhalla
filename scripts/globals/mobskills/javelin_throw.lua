---------------------------------------------
--  Javelin Throw
--
--  Family: Mamool Ja (DRG)
--  Description: Ranged attack with the equipped weapon, which is lost.
--  Type: Physical (ranged)
--  Notes: LSB ee1f794 id 1735; AnimationSub 0 + DRG only; sets AnimationSub 2 after use.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target, mob, skill)
    -- AnimationSub non-zero => weapon already lost (LSB ee1f794)
    if mob:AnimationSub() == 0 and mob:getMainJob() == JOBS.DRG then
        return 0;
    end
    return 1;
end;

function onMobWeaponSkill(target, mob, skill)
    local info = MobRangedMove(mob, target, skill, 1, 1, 1.0, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_PIERCE, info.hitslanded);
    mob:AnimationSub(2); -- loses javelin (LSB setFinalAnimationSub 2)
    target:delHP(dmg);
    return dmg;
end;
