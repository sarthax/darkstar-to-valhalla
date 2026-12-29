-----------------------------------
-- Tartarus Torpor
-- Staff weapon skill
-- Skill Level: N/A
-- Puts to sleep enemies within the area of effect and lowers their
-- magical defense and magical evasion. Duration of effect varies with TP.
-- Available while Samudra is equipped during Campaign battles.
-- Deals no damage. All three effects land or miss together and share duration.
-- Element: Dark
-- 100%TP    200%TP    300%TP
-- 20s       30s       40s
-- Sources: LSB ee1f794 scripts/actions/weaponskills/tartarus_torpor.lua
-- MDEF/MEVA down power 5 is TODO Capture in LSB (same as LSB).
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/settings");
require("scripts/globals/weaponskills");
require("scripts/globals/magic");
-----------------------------------

function onUseWeaponSkill(player, target, wsID, tp, primary, action, taChar)

    local resist = applyResistanceAddEffect(player, target, ELE_DARK, 0);
    if (resist < 0.5) then
        return 0, 0, false, 0;
    end

    -- duration = 10 + tp/100 → 20/30/40 at 1000/2000/3000 TP (LSB)
    local duration = math.floor((10 + tp / 100) * resist);

    -- Sleep + MAGIC_DEF_DOWN + MAGIC_EVASION_DOWN land/miss together (LSB)
    if (target:hasStatusEffect(EFFECT_SLEEP_I) == false and target:hasStatusEffect(EFFECT_SLEEP_II) == false) then
        target:addStatusEffect(EFFECT_SLEEP_I, 1, 0, duration);
    end
    if (target:hasStatusEffect(EFFECT_MAGIC_DEF_DOWN) == false) then
        target:addStatusEffect(EFFECT_MAGIC_DEF_DOWN, 5, 0, duration);
    end
    if (target:hasStatusEffect(EFFECT_MAGIC_EVASION_DOWN) == false) then
        target:addStatusEffect(EFFECT_MAGIC_EVASION_DOWN, 5, 0, duration);
    end

    return 1, 0, false, 0;
end
