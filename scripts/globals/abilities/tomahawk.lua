-----------------------------------
-- Ability: Tomahawk
-- Expends a throwing tomahawk to increase an enemy's physical and magical
-- damage taken.
-- Obtained: Warrior Level 75 Merits
-- Recast Time: 3:00
-- Duration: 0:30 (+0:15 per extra merit beyond the first; merit value 15)
-- Notes: Ammo must be Throwing Tomahawk (18258).
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");
-----------------------------------

function onAbilityCheck(player,target,ability)
    if (player:getEquipID(SLOT_AMMO) == 18258) then
        return 0,0;
    else
        return msgBasic.UNABLE_TO_USE_JA,0;
    end
end;

function onUseAbility(player,target,ability)
    -- duration = 30 + (getMerit - 15); 1/5 → 30s, 5/5 → 90s (LSB ee1f794)
    local duration = 30 + (player:getMerit(MERIT_TOMAHAWK) - 15);
    local power = 25; -- +25% physical/magical damage taken

    target:addStatusEffect(EFFECT_TOMAHAWK, power, 0, duration);

    target:updateClaim(player);
    player:removeAmmo();
    return EFFECT_TOMAHAWK;
end;
