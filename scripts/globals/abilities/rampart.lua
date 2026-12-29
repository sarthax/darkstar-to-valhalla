-----------------------------------
-- Ability: Rampart
-- Grants a Magic Shield effect and enhances defense for party members within area of effect.
-- Obtained: Paladin Level 62
-- Recast Time: 5:00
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
    local duration = 30 + player:getMod(MOD_RAMPART_DURATION);
    -- Iron Will (TRAIT_IRON_WILL = 77): SPELLINTERRUPT = merit value while Rampart is up.
    local ironWill = 0;
    if (target:isPC() and target:hasTrait(77)) then
        ironWill = target:getMerit(MERIT_IRON_WILL);
    end
    target:addStatusEffect(EFFECT_MAGIC_SHIELD, 1, 0, duration, 0, ironWill);
end;
