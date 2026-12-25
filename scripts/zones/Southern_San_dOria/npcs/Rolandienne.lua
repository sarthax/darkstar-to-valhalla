-----------------------------------
--  Area: Southern San dOria
--   NPC: Rolandienne
--  Type: Records of Eminence guide
--  Event ids follow LandSandBoat and were checked against the client's event list
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Southern_San_dOria/TextIDs");
require("scripts/globals/keyitems");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    if (player:getEminenceProgress(1)) then
        player:startEvent(993); -- First Step Forward: speaking with the guide completes it
    elseif (not player:hasKeyItem(MEMORANDOLL)) then
        player:startEvent(994); -- how to begin
    end
    -- the sparks exchange menu is not implemented yet
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
    if (csid == 993 and option == 1 and player:getEminenceProgress(1)) then
        roeOnRecordTrigger(player, 1);
    end
end;
