-----------------------------------
--
--  Nantoto's Records of Eminence quests. Only Teleports by Twilight so far.
--  Cutscenes, their values and the menu choices come from retail captures
--  (2023-09-16); message ids are the client's own.
--
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/roe");

local REQUIRED_OBJECTIVES = 50;
local TELEPOINT_PILGRIMAGE = 386;
local VOUCHER = 8711; -- copper A.M.A.N. voucher
local MSG_NEW_OBJECTIVE = 10525;
local VAR = "TeleportsByTwilight"; -- one bit for each telepoint investigated

-- zone id -> telepoint number (also the order of the flags in Nantoto's reminder) and cutscene
local TELEPOINTS =
{
    [102] = { number = 1, csid = 220 }, -- La Theine Plateau (Holla)
    [108] = { number = 2, csid = 924 }, -- Konschtat Highlands (Dem)
    [117] = { number = 3, csid = 924 }, -- Tahrongi Canyon (Mea)
    [114] = { number = 4, csid = 71 },  -- Eastern Altepa Desert (Altepa)
    [124] = { number = 5, csid = 112 }, -- Yhoator Jungle (Yhoator)
    [112] = { number = 6, csid = 61 },  -- Xarcabard (Vahzl)
};
local ALL_VISITED = 63;

local function visited(player, number)
    return math.floor(player:getVar(VAR) / 2 ^ (number - 1)) % 2;
end

local function completedObjectives(player)
    local count = 0;
    for id = 1, 4095 do
        if (player:getEminenceCompleted(id)) then
            count = count + 1;
        end
    end
    return count;
end

function nantotoOnTrigger(player)
    if (ENABLE_ROE ~= 1) then
        return;
    end

    local status = player:getQuestStatus(JEUNO, TELEPORTS_BY_TWILIGHT);

    if (status == QUEST_COMPLETED) then
        player:startEvent(20038, 0, 1);
    elseif (status == QUEST_ACCEPTED) then
        if (player:getEminenceCompleted(TELEPOINT_PILGRIMAGE)) then
            player:startEvent(20037, 0, 1, 3, 0, 1, 1);
        else
            player:startEvent(20036, visited(player, 1), visited(player, 2), visited(player, 3),
                visited(player, 4), visited(player, 5), visited(player, 6));
        end
    elseif (player:hasKeyItem(MEMORANDOLL) and completedObjectives(player) >= REQUIRED_OBJECTIVES) then
        player:startEvent(20035);
    end
end

function nantotoOnEventFinish(player, npc, csid, option)
    if (csid == 20035 and option == 2) then
        player:addQuest(JEUNO, TELEPORTS_BY_TWILIGHT);
        player:setVar(VAR, 0);
        player:messageText(npc, MSG_NEW_OBJECTIVE, false);
    elseif (csid == 20037) then
        -- the quest stays open until the vouchers can be held
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, VOUCHER);
            return;
        end
        player:addItem(VOUCHER, 3);
        player:messageSpecial(ITEM_OBTAINED + 9, VOUCHER, 3); -- You obtain 3 <item>!
        player:completeQuest(JEUNO, TELEPORTS_BY_TWILIGHT);
        player:setVar(VAR, 0);
    end
end

-- True when the telepoint cutscene was started, so the caller skips its normal behaviour
function teleportsByTwilightOnTrigger(player)
    local point = TELEPOINTS[player:getZoneID()];
    if (ENABLE_ROE ~= 1 or not point
        or player:getQuestStatus(JEUNO, TELEPORTS_BY_TWILIGHT) ~= QUEST_ACCEPTED
        or not player:getEminenceProgress(TELEPOINT_PILGRIMAGE)
        or visited(player, point.number) == 1) then
        return false;
    end

    player:startEvent(point.csid, point.number, 23, 2964);
    return true;
end

function teleportsByTwilightOnEventFinish(player, csid)
    local point = TELEPOINTS[player:getZoneID()];
    if (not point or csid ~= point.csid or not player:getEminenceProgress(TELEPOINT_PILGRIMAGE)) then
        return;
    end

    if (visited(player, point.number) == 0) then
        player:setVar(VAR, player:getVar(VAR) + 2 ^ (point.number - 1));
    end

    if (player:getVar(VAR) == ALL_VISITED) then
        roeOnRecordTrigger(player, TELEPOINT_PILGRIMAGE);
    end
end
