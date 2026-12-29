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

-- LSB itemRewards (highest threshold first). IDs from item_basic.sql / LSB enum/item.lua.
local REWARDS =
{
    {1711, 120}, -- molybdenum_ingot
    {747,  100}, -- orichalcum_ingot
    {2744,  81}, -- angel_skin_orb
    {2705,  41}, -- square_of_foulard
    {2743,  30}, -- oxblood_orb
};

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

local function clearVars(player)
    player:setVar(BITS_VAR, 0);
    player:setVar(COUNT_VAR, 0);
    player:setVar(REMIND_VAR, 0);
    player:setVar(PROG_VAR, 0);
    player:setVar("ProofOfValorTradeSig", 0);
end;

-- Returns true if Raustigne handled the trigger (caller should return).
-- LSB: <20 sigs → once-per-zone MUST_GATHER + CURRENT_PETITIONS; >=20 → CS 148.
function wotg_proof_of_valor.onRaustigneTrigger(player)
    if (player:getCurrentMission(WOTG) ~= PROOF_OF_VALOR) then
        return false;
    end
    if (player:needToZone() == true) then
        return false;
    end
    local count = wotg_proof_of_valor.getCount(player);
    if (count < 20) then
        player:needToZone(true);
        player:messageSpecial(MUST_GATHER_SIGNATURES, 20);
        player:messageSpecial(CURRENT_PETITIONS, 0, count, NORTHBOUND_PETITION);
        return true;
    end
    player:startEvent(148, player:getCampaignAllegiance(), count);
    return true;
end;

-- LSB CS 148 finish: option==1 → reward by signature tier + complete; else must zone.
function wotg_proof_of_valor.onRaustigneFinish(player, csid, option)
    if (csid ~= 148) then
        return false;
    end
    if (option ~= 1) then
        player:needToZone(true);
        return true;
    end
    local count = wotg_proof_of_valor.getCount(player);
    local rewardId = nil;
    for i = 1, #REWARDS do
        if (count >= REWARDS[i][2]) then
            rewardId = REWARDS[i][1];
            break;
        end
    end
    if (rewardId ~= nil) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, rewardId);
            return true;
        end
        player:addItem(rewardId);
        player:messageSpecial(ITEM_OBTAINED, rewardId);
    end
    if (player:hasKeyItem(NORTHBOUND_PETITION)) then
        player:delKeyItem(NORTHBOUND_PETITION);
    end
    clearVars(player);
    player:completeMission(WOTG, PROOF_OF_VALOR);
    player:addMission(WOTG, A_SANGUINARY_PRELUDE);
    return true;
end;

return wotg_proof_of_valor;
