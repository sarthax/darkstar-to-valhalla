-----------------------------------
-- Area: Riverne - Site #B01
-- NPC:  ??? (qm2)
-- Quest: Spice Gals — Rivernewort
-- !pos -517.137 0.094 689.199 29
-- npc_list name qm2 / id 16896235 (LSB script alias qm_rivernewort)
-----------------------------------
package.loaded["scripts/zones/Riverne-Site_B01/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/zones/Riverne-Site_B01/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local spiceStatus = player:getQuestStatus(SANDORIA, SPICE_GALS);

    if (
        player:getVar("SpiceGals_Prog") == 1
        and (spiceStatus == QUEST_ACCEPTED or spiceStatus == QUEST_COMPLETED)
        and not player:hasKeyItem(RIVERNEWORT)
    ) then
        player:addKeyItem(RIVERNEWORT);
        player:messageSpecial(KEYITEM_OBTAINED, RIVERNEWORT);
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
