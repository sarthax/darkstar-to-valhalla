-----------------------------------
-- Ability: Mana Wall
-- Allows you to take damage with MP.
-- Obtained: Black Mage Level 76
-- Recast Time: 10:00
-- Duration: 5:00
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
    -- Status effect applies MOD_DMG; MP conversion of absorbed damage needs engine support.
    player:addStatusEffect(EFFECT_MANA_WALL,1,0,300);
    return EFFECT_MANA_WALL;
end;
