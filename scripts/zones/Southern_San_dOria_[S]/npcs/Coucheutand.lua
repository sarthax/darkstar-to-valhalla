-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Coucheutand
-- Involved in WotG M21 Proof of Valor (LSB 21_Proof_of_Valor @ ee1f794)
-- !pos -12 2 1 80
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/wotg_proof_of_valor");

-- item_basic.sql + LSB scripts/enum/item.lua
local ORC_ITEMS =
{
    [16656] = 5,  -- orcish_axe
    [2510]  = 10, -- orc_helmet
    [2511]  = 10, -- orc_pauldron
    [554]   = 15, -- gold_orcmask
};

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getCurrentMission(WOTG) ~= PROOF_OF_VALOR
        or wotg_proof_of_valor.hasBit(player, 15)
        or wotg_proof_of_valor.hasRemind(player, 1) == false
        or trade:getGil() ~= 0) then
        return;
    end
    for itemId, sigs in pairs(ORC_ITEMS) do
        if (trade:hasItemQty(itemId, 1) and trade:getItemCount() == 1) then
            player:setVar("ProofOfValorTradeSig", sigs);
            player:startEvent(136, itemId);
            return;
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and wotg_proof_of_valor.hasBit(player, 15) == false) then
        wotg_proof_of_valor.ensurePetition(player);
        if (wotg_proof_of_valor.hasRemind(player, 1) == false) then
            player:startEvent(132);
        else
            player:startEvent(142);
        end
    else
        player:startEvent(0x036);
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
    if (csid == 132) then
        wotg_proof_of_valor.setRemind(player, 1);
    elseif (csid == 136) then
        player:tradeComplete();
        local n = player:getVar("ProofOfValorTradeSig");
        player:setVar("ProofOfValorTradeSig", 0);
        wotg_proof_of_valor.completePetition(player, 15, n);
    end
end;
