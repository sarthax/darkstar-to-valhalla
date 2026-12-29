-----------------------------------
-- Ability: Efflux
-- If the next spell you cast is a physical Blue Magic spell, a TP bonus will be granted.
-- Obtained: Blue Mage Level 83
-- Recast Time: 3:00
-- Duration: 1:00 or next physical Blue Magic spell
-- Mirrors LandSandBoat scripts/actions/abilities/efflux.lua & job_utils/blue_mage.lua
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onAbilityCheck(player, target, ability)
    return 0, 0;
end;

function onUseAbility(player, target, ability)
    player:addStatusEffect(EFFECT_EFFLUX, 1000, 0, 60);
    return EFFECT_EFFLUX;
end;
