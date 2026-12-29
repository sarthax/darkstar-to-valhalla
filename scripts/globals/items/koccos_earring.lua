-----------------------------------------
-- ID: 15998
-- Item: Kocco's Earring
-- Enchantment: Reraise II (2 hours)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/koccos_earring.lua
-- via DSP reraise_earring.lua pattern.
-----------------------------------------

require("scripts/globals/status");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    return 0;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    local power = 2;
    local duration = 7200;
    if (target:hasStatusEffect(EFFECT_RERAISE) == true) then
        local effect = target:getStatusEffect(EFFECT_RERAISE);
        local oPower = effect:getPower();
        if (oPower > power) then
            target:messageBasic(283);
        else
            target:delStatusEffect(EFFECT_RERAISE);
            target:addStatusEffect(EFFECT_RERAISE,power,0,duration);
        end
    else
        target:addStatusEffect(EFFECT_RERAISE,power,0,duration);
    end
end;
