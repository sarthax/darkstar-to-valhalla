-----------------------------------
--  Area: Aht Urhgan Whitegate
--  NPC:  Mhasbaf
--  Type: Standard NPC
-- !pos 54.701 -6.999 11.387 50
-- Involved: Led Astray (LSB ee1f794); Arts and Crafts (upstream #118/#234)
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local ledStatus = player:getQuestStatus(AHT_URHGAN, LED_ASTRAY);
    local ledProg = player:getVar("LedAstray_Prog");

    -- Led Astray (active) above Arts / default
    if (ledStatus == QUEST_AVAILABLE) then
        player:startEvent(808);
    elseif (ledStatus == QUEST_ACCEPTED and ledProg <= 4) then
        -- LSB oncePerZone reminder 834 while in progress
        if (player:getLocalVar("LedAstray_Mhasbaf834") == 0) then
            player:setLocalVar("LedAstray_Mhasbaf834", 1);
            player:startEvent(834);
        else
            player:startEvent(0x021e); -- 542 default
        end
    -- Arts and Crafts (upstream #118 / #234) — keep when merging
    elseif (player:getQuestStatus(AHT_URHGAN, ARTS_AND_CRAFTS) == QUEST_ACCEPTED
        and bit.band(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 0)) == 0) then
        player:startEvent(510);
    else
        player:startEvent(0x021e); -- 542 default (LSB DefaultActions)
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
    if (csid == 808) then
        player:addQuest(AHT_URHGAN, LED_ASTRAY);
        player:setVar("LedAstray_Prog", 0);
        player:setVar("LedAstray_Stage", 0);
    elseif (csid == 510) then
        player:setVar("ArtsAndCrafts_Prog", bit.bor(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 0)));
    end
end;
