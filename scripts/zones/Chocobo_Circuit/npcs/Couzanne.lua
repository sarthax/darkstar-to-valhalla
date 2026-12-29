-----------------------------------
-- Area: Chocobo Circuit
--  NPC: Couzanne
-- Ported from LandSandBoat; event ids not yet checked against a retail capture.
-----------------------------------
function onTrade(player, npc, trade)
end

function onTrigger(player, npc)
    player:startEvent(332)
end

function onEventUpdate(player, csid, option)
end

function onEventFinish(player, csid, option)
end
