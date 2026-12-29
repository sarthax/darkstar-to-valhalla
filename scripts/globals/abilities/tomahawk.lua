-----------------------------------
-- Ability: Tomahawk
-- Expends a throwing tomahawk to lower an enemy's physical and magical defense.
-- Obtained: Warrior Level 75 Merits
-- Recast Time: 3:00
-- Duration: 0:30 (+0:15 per extra merit beyond the first; merit value 15)
-- Notes: Ammo must be Throwing Tomahawk (18258). DSP has no EFFECT_TOMAHAWK
--        (LSB id 805 > MAX_EFFECTID 802); apply DEFENSE_DOWN + MAGIC_DEF_DOWN
--        at power 25 (~25% SDT reduction per LSB ee1f794 / warrior.useTomahawk).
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
    local power = 25;

    target:addStatusEffect(EFFECT_DEFENSE_DOWN, power, 0, duration);
    target:addStatusEffect(EFFECT_MAGIC_DEF_DOWN, power, 0, duration);

    target:updateClaim(player);
    player:removeAmmo();
    return EFFECT_DEFENSE_DOWN;
end;
