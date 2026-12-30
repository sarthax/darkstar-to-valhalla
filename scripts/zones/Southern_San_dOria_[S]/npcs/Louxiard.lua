-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Louxiard
-- !pos -93 -4 49 80
-- Quest: Gifts of the Griffon
-- Involved in WotG M21 Proof of Valor (LSB 21_Proof_of_Valor @ ee1f794)
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/quests");
require("scripts/globals/wotg_proof_of_valor");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(CRYSTAL_WAR,GIFTS_OF_THE_GRIFFON) == QUEST_ACCEPTED and player:getVar("GiftsOfGriffonProg") == 2) then
        local mask = player:getVar("GiftsOfGriffonPlumes");
        if (trade:hasItemQty(2528,1) and trade:getItemCount() == 1 and not player:getMaskBit(mask,1)) then
            player:startEvent(0x01A); -- Gifts of Griffon Trade
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCampaignAllegiance() > 0 and player:getQuestStatus(CRYSTAL_WAR,GIFTS_OF_THE_GRIFFON) == QUEST_AVAILABLE) then
        player:startEvent(0x015); -- Gifts of Griffon Quest Start

    elseif (player:getQuestStatus(CRYSTAL_WAR,GIFTS_OF_THE_GRIFFON) == QUEST_ACCEPTED and player:getVar("GiftsOfGriffonProg") == 0) then
        player:startEvent(0x016); -- Gifts of Griffon Stage 2 Cutscene

    elseif (player:getQuestStatus(CRYSTAL_WAR,GIFTS_OF_THE_GRIFFON) == QUEST_ACCEPTED and player:getVar("GiftsOfGriffonProg") == 1) then
        player:startEvent(0x027); -- Gifts of Griffon Stage 2 Dialogue

    elseif (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and wotg_proof_of_valor.hasBit(player, 4) == false) then
        wotg_proof_of_valor.ensurePetition(player);
        player:startEvent(119);

    else
        player:startEvent(0x025); -- Default Dialogue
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
    if (csid == 0x015) then
        player:addQuest(CRYSTAL_WAR,GIFTS_OF_THE_GRIFFON); -- Gifts of Griffon Quest Start

    elseif (csid == 0x016) then
        player:setVar("GiftsOfGriffonProg",1); -- Gifts of Griffon Stage 2

    elseif (csid == 0x01A) then
        player:tradeComplete();
        local mask = player:getVar("GiftsOfGriffonPlumes");
        player:setMaskBit(mask,"GiftsOfGriffonPlumes",1,true);

    elseif (csid == 119) then
        wotg_proof_of_valor.completePetition(player, 4, 1);
    end
end;
