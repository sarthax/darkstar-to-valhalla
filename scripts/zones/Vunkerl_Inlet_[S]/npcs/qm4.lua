-----------------------------------
-- Area: Vunkerl Inlet [S]
-- NPC:  qm4
-- Involved in Quest: Redeeming Rocks
-- Ported from LSB ee1f794
-- !pos -412 -29 -45 83
-----------------------------------
package.loaded["scripts/zones/Vunkerl_Inlet_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Vunkerl_Inlet_[S]/TextIDs");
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
    -- REDEEMING_ROCKS = 4 (scripts/globals/quests.lua)
    -- PIECE_OF_KIONITE = 953 (scripts/globals/keyitems.lua)
    if (player:getQuestStatus(CRYSTAL_WAR, REDEEMING_ROCKS) == QUEST_ACCEPTED and
        player:getVar("RedeemingRocksProg") == 3) then
        npcUtil.giveKeyItem(player, PIECE_OF_KIONITE);
        player:setVar("RedeemingRocksProg", 4);
    else
        player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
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
