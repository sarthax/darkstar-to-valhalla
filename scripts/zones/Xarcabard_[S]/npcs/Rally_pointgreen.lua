-----------------------------------
-- Area: Xarcabard [S]
-- NPC:  Rally Point: Green
-- !pos 54.013 -23.402 -203.103 137
-- npc id 17339220 (sql/npc_list.sql) name Rally_pointgreen
-- WotG31 Prelude to a Storm (LSB 31_Prelude_to_a_Storm)
-----------------------------------
package.loaded["scripts/zones/Xarcabard_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Xarcabard_[S]/TextIDs");
require("scripts/globals/missions");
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
    if (player:getCurrentMission(WOTG) == PRELUDE_TO_A_STORM) then
        local status = player:getVar("PreludeToAStorm");
        if (status == 0) then
            player:startEvent(21, 137, 300, 200, 100, 0, 6553620, 0, 0);
        elseif (status == 1 and player:hasKeyItem(MAGELIGHT_SIGNAL_FLARE) == false) then
            player:startEvent(25, 137, 23, 2963);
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
    if (csid == 21) then
        player:addKeyItem(MAGELIGHT_SIGNAL_FLARE);
        player:messageSpecial(KEYITEM_OBTAINED, MAGELIGHT_SIGNAL_FLARE);
        player:setVar("PreludeToAStorm", 1);
    elseif (csid == 25) then
        player:addKeyItem(MAGELIGHT_SIGNAL_FLARE);
        player:messageSpecial(KEYITEM_OBTAINED, MAGELIGHT_SIGNAL_FLARE);
    end
end;
