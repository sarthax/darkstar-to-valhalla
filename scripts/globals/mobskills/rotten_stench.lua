-----------------------------------
-- Rotten Stench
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
    MobStatusEffectMove(mob, target, EFFECT_MAGIC_ACC_DOWN, 50, 0, 120);
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_ACCURACY_DOWN, 50, 0, 120));
    return EFFECT_ACCURACY_DOWN;
end;
