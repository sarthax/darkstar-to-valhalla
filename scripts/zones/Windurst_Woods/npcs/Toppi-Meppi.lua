-----------------------------------
-- Area: Windurst Woods
--  NPC: Toppi-Meppi (Chocobuck exchange; dialogue only, as upstream)
-- Ported from LandSandBoat; not yet checked against retail.
-----------------------------------
function onTrade(player, npc, trade)
end

function onTrigger(player, npc)
    player:startEvent(789, 0) -- 0: not a member of this nation's racing association
end

function onEventUpdate(player, csid, option)
end

function onEventFinish(player, csid, option)
end
