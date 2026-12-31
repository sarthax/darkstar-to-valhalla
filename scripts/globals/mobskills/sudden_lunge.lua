-----------------------------------
-- Sudden Lunge
-- Ported from LandSandBoat.
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

-----------------------------------

function onMobSkillCheck(target, mob, skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local info = MobPhysicalMove(mob, target, skill, 1, 1, 1.5, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_BLUNT, MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    if (dmg > 0) then
        MobStatusEffectMove(mob, target, EFFECT_STUN, 1, 0, 4);
    end
    mob:setHP(mob:getHP() * (100 - math.random(5, 15)) / 100);
    return dmg;
end;
