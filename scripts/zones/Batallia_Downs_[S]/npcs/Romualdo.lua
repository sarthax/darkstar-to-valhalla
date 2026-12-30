-----------------------------------
-- Area: Batallia Downs [S]
-- NPC:  Romualdo
-- Involved in: Message on the Winds
-- !pos 54.304 -13.836 141.055 84
-- Events from LSB ee1f794 Message_on_the_Winds.lua
-----------------------------------
package.loaded["scripts/zones/Batallia_Downs_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Batallia_Downs_[S]/TextIDs");

local SMART_GRENADE = 19202;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(CRYSTAL_WAR, MESSAGE_ON_THE_WINDS);
    local prog = player:getVar("MessageOnWinds_Prog");

    if (status == QUEST_AVAILABLE and prog == 1) then
        player:startEvent(109); -- begin quest (appears in log)
    elseif (status == QUEST_ACCEPTED and prog == 2) then
        player:startEvent(110); -- optional
    elseif (status == QUEST_ACCEPTED and prog == 5) then
        player:startEvent(111); -- complete
    elseif (status == QUEST_COMPLETED) then
        player:startEvent(112);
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
    if (csid == 109) then
        player:addQuest(CRYSTAL_WAR, MESSAGE_ON_THE_WINDS);
        player:setVar("MessageOnWinds_Prog", 2);
    elseif (csid == 111) then
        if (npcUtil.giveItem(player, SMART_GRENADE)) then
            player:addFame(BASTOK, 20);
            player:setVar("MessageOnWinds_Prog", 0);
            player:setVar("MessageOnWinds_PostCS", 1);
            player:completeQuest(CRYSTAL_WAR, MESSAGE_ON_THE_WINDS);
        end
    end
end;
