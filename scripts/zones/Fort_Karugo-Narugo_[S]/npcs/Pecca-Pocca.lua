-----------------------------------
-- Area: Fort Karugo-Narugo [S]
-- NPC:  Pecca-Pocca
-- Involved in Quest: Requiem for the Departed
-- Ported from LSB ee1f794
-- !pos -163 -68 -155 96
-----------------------------------
require("scripts/globals/quests");
require("scripts/globals/keyitems");
require("scripts/globals/npc_util");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- REQUIEM_FOR_THE_DEPARTED = 23 (scripts/globals/quests.lua)
    -- SHEAF_OF_HANDMADE_INCENSE = 970 (scripts/globals/keyitems.lua)
    if (player:getQuestStatus(CRYSTAL_WAR, REQUIEM_FOR_THE_DEPARTED) == QUEST_ACCEPTED) then
        if (player:hasKeyItem(SHEAF_OF_HANDMADE_INCENSE)) then
            player:startEvent(233); -- standard dialogue after receiving KI
        else
            player:startEvent(234); -- to receive KI
        end
    else
        player:startEvent(233);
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
    if (csid == 234) then
        npcUtil.giveKeyItem(player, SHEAF_OF_HANDMADE_INCENSE);
    end
end;
