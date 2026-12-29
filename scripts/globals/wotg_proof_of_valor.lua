-----------------------------------
-- WotG M21 Proof of Valor helpers
-- LSB: scripts/missions/wotg/21_Proof_of_Valor.lua @ ee1f794
-- Uses separate charvars (never MissionStatus):
--   ProofOfValorBits  — petition bitfield (LSB Status)
--   ProofOfValorCount — total signatures (LSB Option)
--   ProofOfValorRemind — remind bitfield (LSB Remind)
--   ProofOfValorProg  — Rongelouts progress (LSB Prog)
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");

wotg_proof_of_valor = wotg_proof_of_valor or {};

local BITS_VAR   = "ProofOfValorBits";
local COUNT_VAR  = "ProofOfValorCount";
local REMIND_VAR = "ProofOfValorRemind";
local PROG_VAR   = "ProofOfValorProg";

function wotg_proof_of_valor.ensurePetition(player)
    if (player:getCurrentMission(WOTG) == PROOF_OF_VALOR and player:hasKeyItem(NORTHBOUND_PETITION) == false) then
        player:addKeyItem(NORTHBOUND_PETITION);
        player:messageSpecial(KEYITEM_OBTAINED, NORTHBOUND_PETITION);
    end
end;

function wotg_proof_of_valor.hasBit(player, bit)
    return player:getMaskBit(player:getVar(BITS_VAR), bit);
end;

function wotg_proof_of_valor.hasRemind(player, bit)
    return player:getMaskBit(player:getVar(REMIND_VAR), bit);
end;

function wotg_proof_of_valor.setRemind(player, bit)
    player:setMaskBit(player:getVar(REMIND_VAR), REMIND_VAR, bit, true);
end;

function wotg_proof_of_valor.getProg(player)
    return player:getVar(PROG_VAR);
end;

function wotg_proof_of_valor.setProg(player, value)
    player:setVar(PROG_VAR, value);
end;

function wotg_proof_of_valor.getCount(player)
    return player:getVar(COUNT_VAR);
end;

-- LSB completePetition: set Status bit + increment Option + message
function wotg_proof_of_valor.completePetition(player, bit, numSignatures)
    if (wotg_proof_of_valor.hasBit(player, bit)) then
        return;
    end
    player:setMaskBit(player:getVar(BITS_VAR), BITS_VAR, bit, true);
    local total = player:getVar(COUNT_VAR) + numSignatures;
    player:setVar(COUNT_VAR, total);
    player:messageSpecial(HAVE_GATHERED_SIGNATURE, NORTHBOUND_PETITION, total);
end;

return wotg_proof_of_valor;
