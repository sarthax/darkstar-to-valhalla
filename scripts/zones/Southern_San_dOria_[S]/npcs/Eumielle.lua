-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Eumielle
-- @zone 80
-- !pos 15 2 2
-- Involved in WotG M21 Proof of Valor (LSB 21_Proof_of_Valor @ ee1f794)
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/wotg_proof_of_valor");

local ANGLERS_CASSOULET = 5704; -- LSB item.lua

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR
        and wotg_proof_of_valor.hasRemind(player, 0)
        and trade:hasItemQty(ANGLERS_CASSOULET, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(135);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and wotg_proof_of_valor.hasBit(player, 14) == false) then
        wotg_proof_of_valor.ensurePetition(player);
        if (wotg_proof_of_valor.hasRemind(player, 0) == false) then
            player:startEvent(131);
        else
            player:startEvent(141);
        end
    else
        player:startEvent(0x26E); -- Default Dialogue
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
    if (csid == 131) then
        wotg_proof_of_valor.setRemind(player, 0);
    elseif (csid == 135) then
        player:tradeComplete();
        wotg_proof_of_valor.completePetition(player, 14, 12);
    end
end;
