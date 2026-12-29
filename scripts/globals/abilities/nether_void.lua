-----------------------------------
-- Ability: Nether Void
-- Increases the absorption of your next dark magic spell.
-- Obtained: Dark Knight Level 78
-- Recast Time: 5:00
-- Duration: 1:00 or next Drain/Aspir/Absorb spell
-- Mirrors LandSandBoat scripts/actions/abilities/nether_void.lua & job_utils/dark_knight.lua
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onAbilityCheck(player, target, ability)
    return 0, 0;
end;

function onUseAbility(player, target, ability)
    player:addStatusEffect(EFFECT_NETHER_VOID, 50, 0, 60);
    return EFFECT_NETHER_VOID;
end;
