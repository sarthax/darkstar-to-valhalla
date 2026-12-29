-----------------------------------
-- Ability: Perfect Counter
-- Allows you to counter the next attack directed at you.
-- Obtained: Monk Level 79
-- Recast Time: 1:00
-- Duration: 0:30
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
    -- Engine: attack.cpp counters a missed normal counter as a guaranteed critical, then wears.
    player:addStatusEffect(EFFECT_PERFECT_COUNTER, 2, 0, 30);
end;
