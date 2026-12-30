-----------------------------------
-- Area: Caedarva Mire
-- NPC: ??? (qm9)
-- Involved in quest: The Wayward Automaton
-- !pos 128.882 1.407 -631.431 79
-- NPC id 17101325 from sql/npc_list.sql
-- Events / flow from LSB ee1f794 qm9.lua
-- Mob id CAEDARVA_TOAD 17101145 from scripts/zones/Caedarva_Mire/IDs.lua / mob_spawn_points.sql
-----------------------------------
package.loaded["scripts/zones/Caedarva_Mire/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Caedarva_Mire/TextIDs");

-- From scripts/zones/Caedarva_Mire/IDs.lua / sql/mob_spawn_points.sql
local CAEDARVA_TOAD = 17101145;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local theWaywardAutomaton = player:getQuestStatus(AHT_URHGAN, THE_WAYWARD_AUTOMATION);
    local theWaywardAutomatonProgress = player:getVar("TheWaywardAutomatonProgress");

    if (theWaywardAutomaton == QUEST_ACCEPTED and theWaywardAutomatonProgress == 2) then
        if (player:getVar("TheWaywardAutomatonNM") >= 1) then
            player:startEvent(14); -- CS after toad
        elseif (GetMobAction(CAEDARVA_TOAD) == 0) then
            player:messageSpecial(HIDEOUS_BEAST_EMERGES);
            SpawnMob(CAEDARVA_TOAD):updateClaim(player);
        end
    else
        player:messageSpecial(SOMEONE_SLIPPED);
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
    if (csid == 14) then
        player:setVar("TheWaywardAutomatonProgress", 3);
        player:setVar("TheWaywardAutomatonNM", 0);
    end
end;
