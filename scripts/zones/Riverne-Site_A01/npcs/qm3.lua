-----------------------------------
-- Area: Riverne - Site #A01
-- NPC:  ??? (qm3)
-- Quest: Spice Gals — Rivernewort
-- !pos -514.717 -6.684 -407.314 30
-- npc_list name qm3 / id 16900392 (LSB script alias qm_rivernewort)
-----------------------------------
package.loaded["scripts/zones/Riverne-Site_A01/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/zones/Riverne-Site_A01/TextIDs");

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
