-----------------------------------
-- Area: Chocobo Circuit
--  NPC: Lafaurelle
-----------------------------------

function onTrigger(player,npc)
    player:startEvent(480, 0) -- CRA branch: 0 San d'Oria, 1 Bastok, 2 Windurst
end

function onEventUpdate(player,csid,option)
end

function onEventFinish(player,csid,option)
end
