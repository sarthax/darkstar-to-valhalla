-----------------------------------
-- Tail Lash
-- Ported from LandSandBoat.
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

-----------------------------------

function onMobSkillCheck(target, mob, skill)
    if (target:isBehind(mob)) then
        return 0;
    end
    return 1;
end;

function onMobWeaponSkill(target, mob, skill)
    local info = MobPhysicalMove(mob, target, skill, 1, 1, 3, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_SLASH, MOBPARAM_3_SHADOW);
    target:delHP(dmg);
    if (dmg > 0) then
        MobStatusEffectMove(mob, target, EFFECT_AMNESIA, 1, 0, 60);
    end
    return dmg;
end;
