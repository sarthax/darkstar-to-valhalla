-----------------------------------
-- Area: Chocobo Circuit
--  NPC: ??? (Map of the Chocobo Circuit)
-- Ported from LandSandBoat; not yet checked against retail.
-----------------------------------
package.loaded["scripts/zones/Chocobo_Circuit/TextIDs"] = nil
require("scripts/zones/Chocobo_Circuit/TextIDs")
require("scripts/globals/keyitems")

function onTrade(player, npc, trade)
end

function onTrigger(player, npc)
    if not player:hasKeyItem(MAP_OF_THE_CHOCOBO_CIRCUIT) then
        player:startEvent(344, MAP_OF_THE_CHOCOBO_CIRCUIT)
    end
end

function onEventUpdate(player, csid, option)
end

function onEventFinish(player, csid, option)
    if option == 1 and not player:hasKeyItem(MAP_OF_THE_CHOCOBO_CIRCUIT) then
        player:addKeyItem(MAP_OF_THE_CHOCOBO_CIRCUIT)
        player:messageSpecial(KEYITEM_OBTAINED, MAP_OF_THE_CHOCOBO_CIRCUIT)
    end
end
