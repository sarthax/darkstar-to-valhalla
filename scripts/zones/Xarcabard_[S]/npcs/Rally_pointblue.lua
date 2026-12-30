-----------------------------------
-- Area: Xarcabard [S]
-- NPC:  Rally Point: Blue
-- npc id 17339219 (sql/npc_list.sql) name Rally_pointblue
-- WotG32 Storm's Crescendo (LSB 32_Storms_Crescendo)
-----------------------------------
package.loaded["scripts/zones/Xarcabard_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Xarcabard_[S]/TextIDs");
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
    if (player:getCurrentMission(WOTG) == STORM_S_CRESCENDO) then
        local status = player:getVar("StormsCrescendo");
        if (status == 0) then
            player:startEvent(19, player:getCampaignAllegiance(), 23, 1756, 400, 67108863, 659255957, 4905, 0);
        elseif (status == 1 and player:hasKeyItem(ALCHEMICAL_SIGNAL_FLARE) == false) then
            if (player:getVar("StormsCrescendoTimer") <= vanaDay()) then
                player:startEvent(26, 137, 23, 2964);
            end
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
    if (csid == 19) then
        player:addKeyItem(ALCHEMICAL_SIGNAL_FLARE);
        player:messageSpecial(KEYITEM_OBTAINED, ALCHEMICAL_SIGNAL_FLARE);
        player:setVar("StormsCrescendo", 1);
    elseif (csid == 26) then
        player:addKeyItem(ALCHEMICAL_SIGNAL_FLARE);
        player:messageSpecial(KEYITEM_OBTAINED, ALCHEMICAL_SIGNAL_FLARE);
    end
end;
