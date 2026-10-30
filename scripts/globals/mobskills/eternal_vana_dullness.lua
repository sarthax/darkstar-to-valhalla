---------------------------------------------
-- Eternal Vana Dullness (Ullegore, Mumor's Encore phase 3 opener) -- mobskill 3871, anim 149
-- Capture 473 msg 189: party max HP -> 1, MP -> 0, brief Sleep, "Ullegore's Gloom" (damage capped 1-2).
-- Gloom (damage cap 1-2) is NOT implemented yet; only HP/MP squeeze + Sleep.
-- Shining Epilogue (3872) clears it. Durations are PLACEHOLDERS.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

function onMobSkillCheck(target, mob, skill)
    return 0
end;

function onMobWeaponSkill(target, mob, skill)
    target:setHP(1)
    target:setMP(0)
    target:addStatusEffect(EFFECT_SLEEP_I, 1, 0, 5)
    skill:setMsg(msgBasic.USES)
    return 0
end;
