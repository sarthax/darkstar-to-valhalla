-----------------------------------
-- Area: Chocobo Circuit
--  NPC: Reinwald
-- Ported from LandSandBoat; event ids not yet checked against a retail capture.
-----------------------------------
require("scripts/globals/shop")

function onTrade(player, npc, trade)
end

function onTrigger(player, npc)
    showShop(player, STATIC, { 2389, 750, 2390, 750, 2391, 750, 2392, 750, 2393, 750 })
end

function onEventUpdate(player, csid, option)
end

function onEventFinish(player, csid, option)
end
