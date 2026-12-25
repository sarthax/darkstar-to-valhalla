-----------------------------------
--  Area: Windurst Woods
--   NPC: Fhelm Jobeizat
--  Type: Records of Eminence guide
--  Event ids follow LandSandBoat and were checked against the client's event list
-----------------------------------
package.loaded["scripts/zones/Windurst_Woods/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Windurst_Woods/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/sparkshop");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    if (player:getEminenceProgress(1)) then
        player:startEvent(848, 0, player:getGil()); -- First Step Forward: speaking with the guide completes it
    elseif (not player:hasKeyItem(MEMORANDOLL)) then
        player:startEvent(849); -- how to begin
    else
        player:messageSpecial(TURNING_IN_SPARKS);
        sparkShopOnTrigger(player, 850);
    end
end;

function onEventUpdate(player,csid,option)
    if (csid == 850) then
        sparkShopOnEventUpdate(player, option);
    end
end;

function onEventFinish(player,csid,option)
    if (csid == 848 and option == 1 and player:getEminenceProgress(1)) then
        roeOnRecordTrigger(player, 1);
    end
end;
