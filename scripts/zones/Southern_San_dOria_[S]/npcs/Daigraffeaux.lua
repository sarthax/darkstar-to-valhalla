-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Daigraffeaux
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
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and wotg_proof_of_valor.hasBit(player, 3) == false) then
        wotg_proof_of_valor.ensurePetition(player);
        player:startEvent(118, player:getCampaignAllegiance(), 19, 6, 0, 0, 0, 8, 0);
    else
        player:startEvent(0x026C);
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
    if (csid == 118) then
        wotg_proof_of_valor.completePetition(player, 3, 1);
    end
end;
