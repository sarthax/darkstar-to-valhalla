---------------------------------------------
-- Shining Epilogue (Mumor, Mumor's Encore) -- mobskill 3872, anim 2592
-- Capture 473: removes Ullegore's Gloom, full heal, then Haste / Protect V / Shell V on the party.
-- Buff magnitudes and durations are PLACEHOLDERS (wiki also lists Aurorastorm).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

function onMobSkillCheck(target, mob, skill)
    return 0
end;

function onMobWeaponSkill(target, mob, skill)
    target:setHP(target:getMaxHP())
    target:setMP(target:getMaxMP())
    target:addStatusEffect(EFFECT_HASTE, 1500, 0, 300)
    target:addStatusEffect(EFFECT_PROTECT, 175, 0, 1800)
    target:addStatusEffect(EFFECT_SHELL, 24, 0, 1800)
    skill:setMsg(msgBasic.USES)
    mob:setLocalVar("epilogueDone", os.time())
    return 0
end;
