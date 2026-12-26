-----------------------------------
--
--  Records of Eminence: A.M.A.N. Reclaimer (buys equipment for reclamation marks).
--  Event parameters follow a retail capture and the client's event script:
--  accepting returns parameter 4, declining returns -10.
--
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/keyitems");

local MARKS_PER_VOUCHER = 1000; -- the client's event text data
local CONFIRM_TOKEN   = 904;    -- value retail sent in parameter 4

local VAR_MARKS    = "AMANReclaimMarks";
local VAR_VOUCHERS = "AMANCopperVouchers";

-- Marks per item. Only values seen on retail are listed.
local reclaimValues = {
    [27618] = 600, -- laic mantle
};

local function participating(player)
    return ENABLE_ROE == 1 and player:hasKeyItem(MEMORANDOLL);
end

local function offeredItem(trade)
    if (trade:getItemCount() == 1) then
        for itemid, marks in pairs(reclaimValues) do
            if (trade:hasItemQty(itemid, 1)) then
                return itemid, marks;
            end
        end
    end
    return nil;
end

function reclaimerOnTrade(player, trade, tradeCsid, refusedText, notParticipatingText)
    if (not participating(player)) then
        player:messageSpecial(notParticipatingText);
        return;
    end

    local itemid, marks = offeredItem(trade);
    if (not itemid) then
        player:messageSpecial(refusedText);
        return;
    end

    local current = player:getVar(VAR_MARKS);
    local total = current + marks;
    local vouchers = math.floor(total / MARKS_PER_VOUCHER);

    player:setLocalVar("ReclaimItem", itemid);
    player:startEvent(tradeCsid, marks, itemid, total % MARKS_PER_VOUCHER, vouchers, CONFIRM_TOKEN, current);
end

function reclaimerOnTrigger(player, talkCsid)
    player:startEvent(talkCsid);
end

function reclaimerOnEventFinish(player, csid, option, tradeCsid)
    if (csid ~= tradeCsid) then
        return;
    end

    local marks = reclaimValues[player:getLocalVar("ReclaimItem")];
    player:setLocalVar("ReclaimItem", 0);

    if (option == CONFIRM_TOKEN and marks) then
        local total = player:getVar(VAR_MARKS) + marks;
        player:tradeComplete();
        player:setVar(VAR_MARKS, total % MARKS_PER_VOUCHER);
        player:setVar(VAR_VOUCHERS, player:getVar(VAR_VOUCHERS) + math.floor(total / MARKS_PER_VOUCHER));
    end
end
