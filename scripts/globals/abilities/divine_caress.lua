-----------------------------------
-- Ability: Divine Caress
-- If the next spell you cast cures a status ailment, your target will gain enhanced resistance to that ailment.
-- Obtained: White Mage Level 83
-- Recast Time: 0:01:00
-- Duration: 0:01:00
-----------------------------------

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
    player:addStatusEffect(EFFECT_DIVINE_CARESS_I,3,0,60);
    return EFFECT_DIVINE_CARESS_I;
end;
