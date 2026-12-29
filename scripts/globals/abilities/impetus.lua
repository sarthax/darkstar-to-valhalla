-----------------------------------
-- Ability: Impetus
-- Enhances attack and critical hit rate with each successive melee attack you land.
-- Obtained: Monk Level 88
-- Recast Time: 5:00
-- Duration: 3:00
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
    player:delStatusEffectSilent(EFFECT_IMPETUS);
    player:addStatusEffect(EFFECT_IMPETUS, 0, 0, 180);
end;
