-----------------------------------
-- Area: Aydeewa Subterrane
-- NPC: 15 (display ???) — blank_omens in LSB ee1f794
-- !pos 342.129 36.509 -24.856 68
-- NPC id 17056406 → sql/npc_list.sql (Valhalla name is "15"; do not rename)
-- Involved: Omens (BLU AF2)
-----------------------------------
package.loaded["scripts/zones/Aydeewa_Subterrane/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Aydeewa_Subterrane/TextIDs");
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
    if (player:getQuestStatus(AHT_URHGAN,OMENS) == QUEST_ACCEPTED and player:getVar("Omens_Prog") == 3) then
        player:startEvent(9);
    else
        player:messageSpecial(NOTHING_HAPPENS);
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
    if (csid == 9) then
        player:setVar("Omens_Prog",4);
    end
end;
