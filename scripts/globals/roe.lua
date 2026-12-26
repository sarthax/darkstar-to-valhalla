-----------------------------------
--
--  Records of Eminence: objective checks and rewards.
--  Behaviour follows LandSandBoat's scripts/globals/roe.lua. The server core
--  (src/map/roe.cpp) keeps the saved log and calls roeOnRecordTrigger.
--
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/roe_records");

local SPARKS_CAP = 99999;

-- basic message ids, checked against the client's action message list
local MSG_COMPLETE          = 690;
local MSG_REPEAT_OR_CANCEL  = 691;
local MSG_RECEIVE_SPARKS    = 692;
local MSG_BONUS_ITEM        = 693;
local MSG_UNABLE_BONUS_ITEM = 695;
local MSG_YET_TO_RECEIVE    = 696;
local MSG_FIRST_TIME_SPARKS = 707;
local MSG_BONUS_ITEM_PLURAL = 709;

local function meetsRequirements(entry, player, params)
    if (entry.mobXP and not params.mobXP) then
        return false;
    end
    if (entry.levelSync and not player:hasStatusEffect(EFFECT_LEVEL_SYNC)) then
        return false;
    end
    if (entry.zone and not entry.zone[player:getZoneID()]) then
        return false;
    end
    if (entry.mobName and not (params.mobName and entry.mobName[params.mobName])) then
        return false;
    end
    if (entry.mobFamily and not (params.mobFamily and entry.mobFamily[params.mobFamily])) then
        return false;
    end
    if (entry.zoneNot and entry.zoneNot[player:getZoneID()]) then
        return false;
    end
    return true;
end

local function completeRecord(player, recordID, entry)
    local reward = entry.reward;
    local firstTime = not player:getEminenceCompleted(recordID);

    -- the item is only given the first time, and nothing is awarded if it cannot be held
    local item = firstTime and reward.item or nil;
    if (item) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageBasic(MSG_UNABLE_BONUS_ITEM);
            return false;
        end
        player:addItem(item[1], item[2]);
    end

    player:messageBasic(MSG_COMPLETE, recordID);

    if (reward.sparks) then
        local sparks = reward.sparks * (firstTime and 3 or 1);
        local total = math.min(player:getCurrency("spark_of_eminence") + sparks, SPARKS_CAP);
        player:setCurrency("spark_of_eminence", total);
        player:messageBasic(firstTime and MSG_FIRST_TIME_SPARKS or MSG_RECEIVE_SPARKS, sparks, total);
    end

    if (reward.exp) then
        player:addExp(reward.exp);
    end

    if (item) then
        player:messageBasic(item[2] > 1 and MSG_BONUS_ITEM_PLURAL or MSG_BONUS_ITEM, item[1], item[2]);
    end

    if (reward.deeds) then
        -- Deeds of Heroism, spent nowhere: the A.M.A.N. Validator compares the total with each reward
        local deeds = player:getVar("AMANDeeds") + reward.deeds;
        player:setVar("AMANDeeds", deeds);
        player:PrintToPlayer(string.format("You receive %d deeds of heroism (total: %d).", reward.deeds, deeds));
    end

    if (entry.repeatable) then
        player:messageBasic(MSG_REPEAT_OR_CANCEL);
    end
    player:setEminenceCompleted(recordID, entry.repeatable);

    if (reward.keyItem) then
        player:addKeyItem(reward.keyItem);
        -- only key item reward in this slice is from the guide NPCs, whose zones define this text
        if (KEYITEM_OBTAINED) then
            player:messageSpecial(KEYITEM_OBTAINED, reward.keyItem);
        end
    end

    return true;
end

-- Advances one objective the player has taken. params: mobXP, mobName, mobFamily (kills), claim (from the menu)
function roeOnRecordTrigger(player, recordID, params)
    params = params or {};

    local entry = roeRecords[recordID];
    local progress = player:getEminenceProgress(recordID);
    if (not entry or not progress) then
        return;
    end

    -- at the goal already: the reward is waiting for inventory space
    local waiting = progress >= entry.goal;

    if (params.claim) then
        if (waiting) then
            completeRecord(player, recordID, entry);
        end
        return;
    end

    if (not meetsRequirements(entry, player, params)) then
        return;
    end

    if (waiting) then
        player:messageBasic(MSG_YET_TO_RECEIVE);
        return;
    end

    progress = progress + 1;
    if (progress < entry.goal) then
        player:setEminenceProgress(recordID, progress, entry.goal);
    elseif (not completeRecord(player, recordID, entry)) then
        player:setEminenceProgress(recordID, entry.goal);
    end
end

-- Advances taken objectives that count an activity rather than a kill, e.g. "chocoboRace"
function roeOnEvent(player, event)
    if (ENABLE_ROE ~= 1) then
        return;
    end
    for recordID, entry in pairs(roeRecords) do
        if (entry.event == event and player:getEminenceProgress(recordID)) then
            roeOnRecordTrigger(player, recordID, {});
        end
    end
end

-- With ENABLE_ROE off nothing is registered and the server sends and accepts nothing
if (ENABLE_ROE == 1) then
    RoeParseRecords(roeRecords);
end
