---------------------------------------------
--  Perdition
--
--  Description: Instant K.O.
--  Type: Magical
--  Notes: LSB ee1f794. Fails on undead, MAGIC_SHIELD, or DEATHRES roll.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/msg");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    if (
        target:isUndead()
        or target:hasStatusEffect(EFFECT_MAGIC_SHIELD)
        or math.random(1, 100) <= target:getMod(MOD_DEATHRES)
    ) then
        skill:setMsg(msgBasic.NO_EFFECT);
        return 0;
    end

    target:setHP(0);
    return 0;
end;
