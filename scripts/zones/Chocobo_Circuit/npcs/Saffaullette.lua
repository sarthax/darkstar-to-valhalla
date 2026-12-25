-----------------------------------
-- Area: Chocobo Circuit
--  NPC: Saffaullette
-- Ported from LandSandBoat; event ids not yet checked against a retail capture.
-----------------------------------
require("scripts/globals/keyitems")
local stands = require("scripts/globals/chocobo_racing/stands")

function onTrade(player, npc, trade)
end

function onTrigger(player, npc)
    stands.onTrigger(player, 4)
end

function onEventUpdate(player, csid, option)
    stands.onEventUpdate(player, option)
end

function onEventFinish(player, csid, option)
    stands.onEventFinish(player)
end
