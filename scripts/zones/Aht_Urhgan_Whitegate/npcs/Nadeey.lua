-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Nadeey
-- Standard Info NPC
-- Involved in Mission: ToAU Confessions of Royalty / Easterly Winds flavor
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");
require("scripts/globals/missions");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- LSB 05_Confessions_of_Royalty / adjacent chain: CS 3025
    if (player:getCurrentMission(TOAU) == CONFESSIONS_OF_ROYALTY
        or player:getCurrentMission(TOAU) == EASTERLY_WINDS) then
        player:startEvent(3025,0,0,0,0,0,0,0,0,0);
    else
        player:startEvent(0x00FB);
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;
