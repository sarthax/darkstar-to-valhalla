-----------------------------------
-- Area: Southern San d'Oria
-- NPC:  Rouva
-- Quest: Spice Gals
-- Involved in Quest: Lure of the Wildcat (San d'Oria)
-- !pos -17 2 10 230
--
-- LSB ee1f794: scripts/quests/sandoria/Spice_Gals.lua
-------------------------------------
package.loaded["scripts/zones/Southern_San_dOria/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/globals/quests");
require("scripts/globals/common");
require("scripts/zones/Southern_San_dOria/TextIDs");

local MIRATETES_MEMOIRS = 4247;

local function spiceGalsReady(player)
    return player:hasCompletedMission(COP, ANCIENT_VOWS)
        and player:getVar("SpiceGals_Prog") == 0
        and player:getVar("SpiceGals_Wait") ~= getConquestTally();
end

local function giveMemoirs(player)
    if (player:getFreeSlotsCount() == 0) then
        player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, MIRATETES_MEMOIRS);
        return false;
    end

    player:addItem(MIRATETES_MEMOIRS);
    player:messageSpecial(ITEM_OBTAINED, MIRATETES_MEMOIRS);
    return true;
end

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    if (player:getQuestStatus(SANDORIA,FLYERS_FOR_REGINE) == QUEST_ACCEPTED) then
        if (trade:hasItemQty(532,1) and trade:getItemCount() == 1) then -- Trade Magicmart_flyer
            player:messageSpecial(FLYER_REFUSED);
        end
    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local WildcatSandy = player:getVar("WildcatSandy");
    local spiceStatus = player:getQuestStatus(SANDORIA, SPICE_GALS);
    local spiceProg = player:getVar("SpiceGals_Prog");

    if (player:getQuestStatus(SANDORIA,LURE_OF_THE_WILDCAT_SAN_D_ORIA) == QUEST_ACCEPTED and player:getMaskBit(WildcatSandy,2) == false) then
        player:startEvent(0x0328);
    elseif (spiceGalsReady(player) and spiceStatus == QUEST_AVAILABLE) then
        player:startEvent(724);
    elseif (spiceGalsReady(player) and spiceStatus == QUEST_COMPLETED) then
        player:startEvent(726); -- Repeat after conquest tally
    elseif (spiceProg == 1 and spiceStatus == QUEST_ACCEPTED and player:hasKeyItem(RIVERNEWORT)) then
        player:startEvent(725); -- First completion
    elseif (spiceProg == 1 and spiceStatus == QUEST_COMPLETED and player:hasKeyItem(RIVERNEWORT)) then
        player:startEvent(727); -- Repeat completion
    elseif (spiceProg == 1 and spiceStatus ~= QUEST_AVAILABLE) then
        if (player:getLocalVar("SpiceGals_728") == 0) then
            player:setLocalVar("SpiceGals_728", 1);
            player:startEvent(728);
        else
            player:startEvent(0x0298);
        end
    else
        player:startEvent(0x0298);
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

    if (csid == 0x0328) then
        player:setMaskBit(player:getVar("WildcatSandy"),"WildcatSandy",2,true);
    elseif (csid == 724) then
        player:addQuest(SANDORIA, SPICE_GALS);
        player:setVar("SpiceGals_Prog", 1);
    elseif (csid == 726) then
        player:setVar("SpiceGals_Prog", 1);
    elseif (csid == 725) then
        if (giveMemoirs(player)) then
            player:delKeyItem(RIVERNEWORT);
            player:completeQuest(SANDORIA, SPICE_GALS);
            player:setVar("SpiceGals_Prog", 0);
            player:setVar("SpiceGals_Wait", getConquestTally());
        end
    elseif (csid == 727) then
        if (giveMemoirs(player)) then
            player:delKeyItem(RIVERNEWORT);
            player:setVar("SpiceGals_Prog", 0);
            player:setVar("SpiceGals_Wait", getConquestTally());
        end
    end

end;
