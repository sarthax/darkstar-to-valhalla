-----------------------------------
-- Area: Castle Zvahl Baileys [S]
-- NPC:  Ornate Block
-- !pos 177.834 -25.173 102.199 138
-- npc id 17343148 (sql/npc_list.sql) name OrnateBlock
-- WotG33 re-issue DISTRESS_SIGNAL_FLARE (LSB CS 11)
-----------------------------------
package.loaded["scripts/zones/Castle_Zvahl_Baileys_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Castle_Zvahl_Baileys_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");
require("scripts/globals/common");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == INTO_THE_BEAST_S_MAW
        and player:getVar("IntoTheBeastsMaw") == 4
        and player:hasKeyItem(DISTRESS_SIGNAL_FLARE) == false) then
        if (player:getVar("IntoTheBeastsMawTimer") <= vanaDay()) then
            player:startEvent(11, 138);
        end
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
    if (csid == 11 and option == 1) then
        player:addKeyItem(DISTRESS_SIGNAL_FLARE);
        player:messageSpecial(KEYITEM_OBTAINED, DISTRESS_SIGNAL_FLARE);
    end
end;
