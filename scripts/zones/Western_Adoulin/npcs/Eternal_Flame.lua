-----------------------------------
--  Area: Western Adoulin
--   NPC: Eternal Flame
--  Type: Records of Eminence guide
--  Event ids follow LandSandBoat and were checked against the client's event list
-----------------------------------
package.loaded["scripts/zones/Western_Adoulin/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Western_Adoulin/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/sparkshop");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    if (player:getEminenceProgress(1)) then
        player:startEvent(5079); -- First Step Forward: speaking with the guide completes it
    elseif (not player:hasKeyItem(MEMORANDOLL)) then
        player:startEvent(5080); -- how to begin
    else
        player:messageSpecial(TURNING_IN_SPARKS);
        sparkShopOnTrigger(player, 5081);
    end
end;

function onEventUpdate(player,csid,option)
    if (csid == 5081) then
        sparkShopOnEventUpdate(player, option);
    end
end;

function onEventFinish(player,csid,option)
    if (csid == 5079 and option == 1 and player:getEminenceProgress(1)) then
        roeOnRecordTrigger(player, 1);
    end
end;
