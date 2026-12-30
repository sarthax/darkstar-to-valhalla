-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Rongelouts N Distaud
-- Involved in WotG M21 Proof of Valor (LSB 21_Proof_of_Valor @ ee1f794)
-- !pos 0.067 2 -22 80
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/missions");
require("scripts/globals/wotg_proof_of_valor");

local GNOLE_CLAW = 2521; -- item_basic.sql / LSB GNOLE_CLAW

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(CRYSTAL_WAR,GIFTS_OF_THE_GRIFFON) == QUEST_ACCEPTED and player:getVar("GiftsOfGriffonProg") == 2) then
        local mask = player:getVar("GiftsOfGriffonPlumes");
        if (trade:hasItemQty(2528,1) and trade:getItemCount() == 1 and not player:getMaskBit(mask,3)) then
            player:startEvent(0x019); -- Gifts of Griffon Trade
            return;
        end
    end
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR
        and wotg_proof_of_valor.hasBit(player, 18) == false
        and trade:hasItemQty(GNOLE_CLAW, 1)
        and trade:getItemCount() == 1
        and trade:getGil() == 0) then
        player:startEvent(144);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and wotg_proof_of_valor.hasBit(player, 18) == false) then
        wotg_proof_of_valor.ensurePetition(player);
        if (wotg_proof_of_valor.getProg(player) == 0) then
            if (wotg_proof_of_valor.hasRemind(player, 4) == false) then
                player:startEvent(137);
            else
                player:startEvent(143);
            end
        else
            player:startEvent(138, 80, 60);
        end
        return;
    end
    player:startEvent(0x025C); -- Default Dialogue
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
    if (csid == 0x019) then -- Gifts Of Griffon Trade
        player:tradeComplete();
        local mask = player:getVar("GiftsOfGriffonPlumes");
        player:setMaskBit(mask,"GiftsOfGriffonPlumes",3,true);
    elseif (csid == 137) then
        wotg_proof_of_valor.setRemind(player, 4);
    elseif (csid == 138 and option == 1) then
        wotg_proof_of_valor.completePetition(player, 18, 35);
    elseif (csid == 144) then
        player:tradeComplete();
        if (option == 1) then
            wotg_proof_of_valor.completePetition(player, 18, 35);
        else
            wotg_proof_of_valor.setProg(player, 1);
        end
    end
end;
