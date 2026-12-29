-----------------------------------
-- Area: Vunkerl Inlet [S]
-- NPC:  qm6
-- Involved in Quest: Evil at the Inlet
-- Ported from LSB ee1f794
-- !pos -636 -51 -454 83
-----------------------------------
package.loaded["scripts/zones/Vunkerl_Inlet_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Vunkerl_Inlet_[S]/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- EVIL_AT_THE_INLET = 21
    -- EVIL_WARDING_SEAL = 968
    if (player:getQuestStatus(CRYSTAL_WAR, EVIL_AT_THE_INLET) == QUEST_ACCEPTED and
        player:hasKeyItem(EVIL_WARDING_SEAL)) then
        player:startEvent(112);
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
    if (csid == 112) then
        player:delKeyItem(EVIL_WARDING_SEAL);
    end
end;
