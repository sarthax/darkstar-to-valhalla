-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Sabiliont
-- @zone 80
-- !pos 9 2 -87
-- Quest: Gifts of the Griffon (plume trade)
-- Involved in WotG M21 Proof of Valor (LSB 21_Proof_of_Valor @ ee1f794)
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/quests");
require("scripts/globals/wotg_proof_of_valor");

local GYSAHL_GREENS = 4545; -- LSB BUNCH_OF_GYSAHL_GREENS

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(CRYSTAL_WAR,GIFTS_OF_THE_GRIFFON) == QUEST_ACCEPTED and player:getVar("GiftsOfGriffonProg") == 2) then
        local mask = player:getVar("GiftsOfGriffonPlumes");
        if (trade:hasItemQty(2528,1) and trade:getItemCount() == 1 and not player:getMaskBit(mask,4)) then
            player:startEvent(0x01B); -- Gifts of Griffon Trade
            return;
        end
    end

    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR
        and wotg_proof_of_valor.hasRemind(player, 3)
        and trade:hasItemQty(GYSAHL_GREENS, 1)
        and trade:getGil() == 0) then
        local count = trade:getItemCount();
        if (trade:hasItemQty(GYSAHL_GREENS, count)) then
            local numStacks = math.floor(count / 99);
            local numSignatures = math.min(12, 5 + numStacks);
            player:setVar("ProofOfValorTradeSig", numSignatures);
            player:startEvent(133);
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and wotg_proof_of_valor.hasBit(player, 17) == false) then
        wotg_proof_of_valor.ensurePetition(player);
        if (wotg_proof_of_valor.hasRemind(player, 3) == false) then
            player:startEvent(129);
        else
            player:startEvent(139);
        end
    else
        player:showText(npc, 7054); -- What are you doing here? This is no place for civillians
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
    if (csid == 0x01B) then -- Gifts Of Griffon Trade
        player:tradeComplete();
        local mask = player:getVar("GiftsOfGriffonPlumes");
        player:setMaskBit(mask,"GiftsOfGriffonPlumes",4,true);
    elseif (csid == 129) then
        wotg_proof_of_valor.setRemind(player, 3);
    elseif (csid == 133) then
        player:tradeComplete();
        local n = player:getVar("ProofOfValorTradeSig");
        player:setVar("ProofOfValorTradeSig", 0);
        wotg_proof_of_valor.completePetition(player, 17, n);
    end
end;
