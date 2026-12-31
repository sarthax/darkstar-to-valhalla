-----------------------------------
-- Severing Fang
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
        return 1;
    end
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local info = MobPhysicalMove(mob, target, skill, 1, 1, 2.5, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_PIERCE, MOBPARAM_3_SHADOW);
    target:delHP(dmg);
    if (dmg > 0) then
        MobStatusEffectMove(mob, target, EFFECT_DEFENSE_DOWN, 50, 0, 90);
    end
    return dmg;
end;
