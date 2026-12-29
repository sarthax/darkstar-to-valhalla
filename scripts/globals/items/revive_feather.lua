-----------------------------------------
-- ID: 5258
-- Item: Revive Feather
-- Status Effect: Reraise (power 1)
-- Duration: 8 hours
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/revive_feather.lua
-- via DSP scroll_of_instant_reraise.lua / reraise_earring.lua pattern.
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
    local power = 1;
    local duration = 28800;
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
