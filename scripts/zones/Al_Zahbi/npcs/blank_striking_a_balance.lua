-----------------------------------
-- Area: Al Zahbi
-- NPC: blank_striking_a_balance (???)
-- Involved: Striking a Balance (LSB ee1f794)
-- !pos -42.600 0.000 8.942 48
-- NPC id 16974404 → LSB data/zones/al_zahbi/npcs.yaml (+ sql/slices insert)
-----------------------------------
package.loaded["scripts/zones/Al_Zahbi/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Al_Zahbi/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");

-- LSB Striking_a_Balance.lua positionTable (sourced; not invented)
local POSITION_TABLE =
{
    [1] = {  53,    0,  60 },
    [2] = { -70,    6,  40 },
    [3] = { -40,    6,  70 },
    [4] = {  18,    0, -30 },
    [5] = { -13,    0, -40 },
    [6] = {  39, -0.5, 116 },
    [7] = {  20,    0, -50 },
};

local NPC_ID = 16974404;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(AHT_URHGAN, STRIKING_A_BALANCE) == QUEST_ACCEPTED
        and player:getVar("StrikingBalance_Prog") == 3
        and player:hasKeyItem(MUNAHDAS_PACKAGE) == false) then
        player:setVar("StrikingBalance_Prog", 4);
        local newPos = npcUtil.pickNewPosition(NPC_ID, POSITION_TABLE);
        npc:setPos(newPos.x, newPos.y, newPos.z);
        player:addKeyItem(MUNAHDAS_PACKAGE);
        player:messageSpecial(KEYITEM_OBTAINED, MUNAHDAS_PACKAGE);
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
end;
