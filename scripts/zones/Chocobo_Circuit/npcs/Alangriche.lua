-----------------------------------
-- Area: Chocobo Circuit
--  NPC: Alangriche
-----------------------------------

function onTrigger(player,npc)
    player:startEvent(428, 0) -- CRA branch: 0 San d'Oria, 1 Bastok, 2 Windurst
end

function onEventUpdate(player,csid,option)
end

function onEventFinish(player,csid,option)
end
