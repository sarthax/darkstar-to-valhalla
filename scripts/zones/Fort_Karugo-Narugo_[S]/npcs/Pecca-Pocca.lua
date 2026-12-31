-----------------------------------
-- Area: Fort_Karugo-Narugo_[S]
--  NPC: Pecca-Pocca
-- Type: Quest: Requiem for the Departed
-----------------------------------
package.loaded["scripts/zones/Fort_Karugo-Narugo_[S]/TextIDs"] = nil;
require("scripts/zones/Fort_Karugo-Narugo_[S]/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/titles");

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    if (player:getQuestStatus(CRYSTAL_WAR, REQUIEM_FOR_THE_DEPARTED) == QUEST_ACCEPTED
            and not player:hasKeyItem(SHEAF_OF_HANDMADE_INCENSE)) then
        player:startEvent(234);
    else
        player:startEvent(233);
    end
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 234) then
        player:addKeyItem(SHEAF_OF_HANDMADE_INCENSE);
        player:messageSpecial(KEYITEM_OBTAINED, SHEAF_OF_HANDMADE_INCENSE);
    end
end;
