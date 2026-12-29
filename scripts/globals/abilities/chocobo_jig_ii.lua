-----------------------------------
-- Ability: Chocobo Jig II
-- Increases Movement Speed to party members within the area of effect.
-- Obtained: Dancer Level 70
-- TP Required: 0
-- Recast Time: 1:00
-- Duration: 2:00
-- Mirrors LandSandBoat scripts/actions/abilities/chocobo_jig_ii.lua
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/utils");
-----------------------------------

function onAbilityCheck(player, target, ability)
    return 0, 0;
end;

function onUseAbility(player, target, ability)
    local baseDuration = 120;
    local durationMultiplier = 1.0 + utils.clamp(player:getMod(MOD_JIG_DURATION), 0, 50) / 100;
    local finalDuration = math.floor(baseDuration * durationMultiplier);

    if (target:hasStatusEffect(EFFECT_WEIGHT)) then
        target:delStatusEffect(EFFECT_WEIGHT);
    end

    target:addStatusEffect(EFFECT_QUICKENING, 20, 0, finalDuration);
    return EFFECT_QUICKENING;
end;
