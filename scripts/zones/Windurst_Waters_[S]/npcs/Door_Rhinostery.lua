-----------------------------------
-- Area: Windurst Waters (S)
-- NPC: Door_Rhinostery (south + north share this script name)
-- South !pos 3.168 -5.812 -197.000 94  (npc 17162702) — The Lost Book
-- North !pos 3.168 -5.812 -163.000 94  (npc 17162703)
-- Events/flow → LSB ee1f794 The_Lost_Book.lua (Door_Rhinostery_South)
-----------------------------------
package.loaded["scripts/zones/Windurst_Waters_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Windurst_Waters_[S]/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");
require("scripts/globals/settings");

-- sql/npc_list.sql: south door at z≈-197 is The Lost Book interactable
local RHINOSTERY_SOUTH = 17162702;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (npc:getID() ~= RHINOSTERY_SOUTH) then
        return;
    end

    local lostStatus = player:getQuestStatus(CRYSTAL_WAR, THE_LOST_BOOK);
    local prog = player:getVar("LostBook_Prog");

    -- Offer (LSB: lvl >= 30 and Bronze Ribbon of Service)
    if (lostStatus == QUEST_AVAILABLE
        and player:getMainLvl() >= 30
        and player:hasKeyItem(BRONZE_RIBBON_OF_SERVICE)) then
        player:startEvent(143);
    elseif (lostStatus == QUEST_ACCEPTED and prog == 1) then
        player:startEvent(148); -- optional reminder
    elseif (lostStatus == QUEST_ACCEPTED and prog == 2) then
        player:startEvent(144);
    elseif (lostStatus == QUEST_ACCEPTED and prog == 3) then
        player:startEvent(150); -- optional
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
    if (csid == 143) then
        player:addQuest(CRYSTAL_WAR, THE_LOST_BOOK);
        player:setVar("LostBook_Prog", 1);
    elseif (csid == 144) then
        player:setVar("LostBook_Prog", 3);
    end
end;
