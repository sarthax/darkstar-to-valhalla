-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Machionage
-- @zone 80
-- !pos -255 -3 109
-- Quest: Gifts of the Griffon (plume trade)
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
        if (trade:hasItemQty(2528,1) and trade:getItemCount() == 1 and not player:getMaskBit(mask,0)) then
            player:startEvent(0x01C); -- Gifts of Griffon Trade
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and wotg_proof_of_valor.hasBit(player, 5) == false) then
        wotg_proof_of_valor.ensurePetition(player);
        player:startEvent(120);
    else
        player:startEvent(0x026B); -- Default Dialogue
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
    if (csid == 0x01C) then
        player:tradeComplete();
        local mask = player:getVar("GiftsOfGriffonPlumes");
        player:setMaskBit(mask,"GiftsOfGriffonPlumes",0,true);
    elseif (csid == 120) then
        wotg_proof_of_valor.completePetition(player, 5, 1);
    end
end;
