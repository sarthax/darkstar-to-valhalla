-----------------------------------
-- Ability: Nether Void
-- Increases the absorption of your next dark magic spell.
-- Obtained: Dark Knight Level 78
-- Recast Time: 5:00
-- Duration: 1:00
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");

-----------------------------------
-- onAbilityCheck
-----------------------------------

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

-----------------------------------
-- onUseAbility
-----------------------------------

function onUseAbility(player,target,ability)
    -- Power is % bonus absorption (LSB base 50; JP/gear not in DSP ≤90).
    player:addStatusEffect(EFFECT_NETHER_VOID, 50, 0, 60);
end;
