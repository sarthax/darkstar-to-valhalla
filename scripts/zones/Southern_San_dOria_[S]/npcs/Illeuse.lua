-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Illeuse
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
        if (trade:hasItemQty(2528,1) and trade:getItemCount() == 1 and not player:getMaskBit(mask,2)) then
            player:startEvent(0x01F); -- Gifts of Griffon Trade
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and wotg_proof_of_valor.hasBit(player, 1) == false) then
        wotg_proof_of_valor.ensurePetition(player);
        player:startEvent(115, player:getCampaignAllegiance(), 22);
    else
        player:startEvent(0x0269);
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
    if (csid == 115) then
        wotg_proof_of_valor.completePetition(player, 1, 1);
    end
    if (csid == 0x01F) then -- Gifts of Griffon Trade
        player:tradeComplete();
        local mask = player:getVar("GiftsOfGriffonPlumes");
        player:setMaskBit(mask,"GiftsOfGriffonPlumes",2,true);
    end
end;
