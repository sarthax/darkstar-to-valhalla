-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Tohka Telposkha
-- !pos 22.1 0 22.759 50
-- Involved: Led Astray (LSB ee1f794)
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");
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
    if (player:getQuestStatus(AHT_URHGAN, LED_ASTRAY) == QUEST_ACCEPTED
        and player:getVar("LedAstray_Prog") == 1) then
        player:startEvent(810);
    else
        player:startEvent(0x0297); -- 663 default (LSB DefaultActions)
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
    if (csid == 810) then
        player:setVar("LedAstray_Prog", 2);
    end
end;
