-----------------------------------
-- Area: Mount Zhayolm
-- NPC: SprightlyFoots (Sprightly Footsteps)
-- !pos 822.026 -17.956 176.317 61
-- Involved: Embers of His Past (LSB ee1f794)
-- NPC id 17027548 → sql/npc_list.sql (script name = npc name)
-----------------------------------
package.loaded["scripts/zones/Mount_Zhayolm/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Mount_Zhayolm/TextIDs");
require("scripts/globals/quests");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- Night window: VanadielHour >= 18 or <= 6 (LSB Embers_of_His_Past.lua)
    if (player:getQuestStatus(AHT_URHGAN, EMBERS_OF_HIS_PAST) == QUEST_ACCEPTED
        and player:getVar("EmbersPast_Prog") == 3
        and (VanadielHour() >= 18 or VanadielHour() <= 6)) then
        player:startEvent(15);
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    if (csid == 15) then
        player:setVar("EmbersPast_Prog", 4);
    end
end;
