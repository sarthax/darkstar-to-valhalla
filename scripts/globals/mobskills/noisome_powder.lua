-----------------------------------
-- Noisome Powder
-- Ported from LandSandBoat.
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

-----------------------------------

function onMobSkillCheck(target, mob, skill)
    local hour = VanadielHour();
    if (hour >= 6 and hour <= 18) then
        return 0;
    end
    return 1;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(MobStatusEffectMove(mob, target, EFFECT_ATTACK_DOWN, 40, 0, 120));
    return EFFECT_ATTACK_DOWN;
end;
