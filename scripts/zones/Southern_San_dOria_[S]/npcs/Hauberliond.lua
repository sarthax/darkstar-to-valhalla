-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Hauberliond (sql npc_list 17105510)
-- Involved in WotG M21 Proof of Valor (LSB 21_Proof_of_Valor @ ee1f794)
-- !pos -58.409 1.999 -7.884 80
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/wotg_proof_of_valor");

local CROSSBOW_BOLT = 17336; -- LSB scripts/enum/item.lua CROSSBOW_BOLT

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR
        and wotg_proof_of_valor.hasBit(player, 16) == false
        and wotg_proof_of_valor.hasRemind(player, 2)
        and trade:hasItemQty(CROSSBOW_BOLT, 1)
        and trade:getGil() == 0) then
        local count = trade:getItemCount();
        if (trade:hasItemQty(CROSSBOW_BOLT, count) and count >= 99) then
            local numStacks = math.floor(count / 99);
            local numSignatures = math.min(12, 8 + numStacks);
            player:setVar("ProofOfValorTradeSig", numSignatures);
            player:startEvent(134);
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and wotg_proof_of_valor.hasBit(player, 16) == false) then
        wotg_proof_of_valor.ensurePetition(player);
        if (wotg_proof_of_valor.hasRemind(player, 2) == false) then
            player:startEvent(130);
        else
            player:startEvent(140);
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
    if (csid == 130) then
        wotg_proof_of_valor.setRemind(player, 2);
    elseif (csid == 134) then
        player:tradeComplete();
        local n = player:getVar("ProofOfValorTradeSig");
        player:setVar("ProofOfValorTradeSig", 0);
        wotg_proof_of_valor.completePetition(player, 16, n);
    end
end;
