-----------------------------------
-- Area: Wajaom Woodlands
-- NPC:  Pephredo_Hive
-- Involved in: A Taste of Honey
-- Multiple hive NPCs share this script name (npc_list).
-- Day-gated honey from LSB ee1f794 A_Taste_of_Honey.lua
-----------------------------------
package.loaded["scripts/zones/Wajaom_Woodlands/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/globals/common");
require("scripts/zones/Wajaom_Woodlands/TextIDs");

local POT_OF_WHITE_HONEY = 5562;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local tasteStatus = player:getQuestStatus(AHT_URHGAN, A_TASTE_OF_HONEY);
    if (tasteStatus ~= QUEST_ACCEPTED and tasteStatus ~= QUEST_COMPLETED) then
        return;
    end

    -- Var stores next-available epoch (0 = ready). LSB used NextJstDay expiry.
    local varName = "TasteHoney_" .. tostring(npc:getID());
    if (player:getVar(varName) <= os.time()) then
        if (npcUtil.giveItem(player, POT_OF_WHITE_HONEY)) then
            player:setVar(varName, getMidnight());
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
end;
