-----------------------------------
--
--  Nantoto's Records of Eminence quests. Teleports by Twilight, then Shifty Shades of Prey, the Petals of
--  Recollection objective and To Kill Mocking Birds.
--  Cutscenes, their values and the menu choices come from retail captures
--  (2023-09-16); message ids are the client's own. The objective counts
--  needed to unlock each step are from FFXIclopedia, not from a capture.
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

local SHIFTY_OBJECTIVES = 100;
local PETALS_OBJECTIVES = 103;
local MOCKING_OBJECTIVES = 150;
local CULLING_THE_DARKNESS = 387;
local PETALS_OF_RECOLLECTION = 388;
local GRUDGE = 527;
local OUKA_RANMAN = 4256;
-- times asked before accepting, then times reminded (the cutscenes take the count)
local SHIFTY_VAR = "ShiftyShades";
-- 1 = on the way to Castle Oztroja, 2 = on the way back
local SCENE_VAR = "MockingBirdsScene";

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

-- False (with the usual message) when the player cannot hold the item
local function giveItem(player, itemID, quantity)
    if (player:getFreeSlotsCount() == 0) then
        player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, itemID);
        return false;
    end

    player:addItem(itemID, quantity);
    if (quantity == 1) then
        player:messageSpecial(ITEM_OBTAINED, itemID);
    else
        player:messageSpecial(ITEM_OBTAINED + 9, itemID, quantity); -- You obtain <n> <item>!
    end
    return true;
end

-- Everything after Teleports by Twilight
local function laterQuestsOnTrigger(player)
    local shifty = player:getQuestStatus(JEUNO, SHIFTY_SHADES_OF_PREY);
    local mocking = player:getQuestStatus(JEUNO, TO_KILL_MOCKING_BIRDS);

    if (mocking == QUEST_COMPLETED) then
        player:startEvent(20048, 0, 1, 5);
    elseif (mocking == QUEST_ACCEPTED) then
        if (player:getEminenceCompleted(GRUDGE)) then
            player:startEvent(20047, 0, 7);
        else
            player:startEvent(20046, 0, 7);
        end
    elseif (shifty == QUEST_COMPLETED) then
        local count = completedObjectives(player);
        if (player:getEminenceCompleted(PETALS_OF_RECOLLECTION)) then
            if (count >= MOCKING_OBJECTIVES) then
                player:startEvent(20045, 0, 0, 3, 272, 0, 0, 0, 4);
            else
                player:startEvent(20042, 0, 1, 3);
            end
        elseif (player:hasItem(OUKA_RANMAN)) then
            player:startEvent(20044, 0, 1, 6);
        elseif (count >= PETALS_OBJECTIVES) then
            player:startEvent(20043, 0, 1, 6); -- also replaces a lost ouka ranman
        else
            player:startEvent(20042, 0, 1, 3);
        end
    elseif (shifty == QUEST_ACCEPTED) then
        if (player:getEminenceCompleted(CULLING_THE_DARKNESS)) then
            player:startEvent(20041, 0, 1, 3);
        else
            player:startEvent(20040, math.max(player:getVar(SHIFTY_VAR), 1), 1, 3);
        end
    elseif (completedObjectives(player) >= SHIFTY_OBJECTIVES) then
        player:startEvent(20039, math.min(player:getVar(SHIFTY_VAR), 1), 1, 3);
    else
        player:startEvent(20038, 0, 1);
    end
end

local function laterQuestsOnEventFinish(player, npc, csid, option)
    if (csid == 20039) then
        if (option == 1) then
            player:addQuest(JEUNO, SHIFTY_SHADES_OF_PREY);
            player:setVar(SHIFTY_VAR, 1);
            player:messageText(npc, MSG_NEW_OBJECTIVE, false);
        else
            player:setVar(SHIFTY_VAR, 1);
        end
    elseif (csid == 20040) then
        player:setVar(SHIFTY_VAR, 2);
    elseif (csid == 20041 and giveItem(player, VOUCHER, 5)) then
        player:completeQuest(JEUNO, SHIFTY_SHADES_OF_PREY);
        player:setVar(SHIFTY_VAR, 0);
    elseif (csid == 20043 and giveItem(player, OUKA_RANMAN, 1)) then
        player:messageText(npc, MSG_NEW_OBJECTIVE, false);
    elseif (csid == 20045 and option == 1) then
        player:setVar(SCENE_VAR, 1);
        player:setPos(-223.357, 0.324, -20.793, 63, 151);
    elseif (csid == 20047 and giveItem(player, VOUCHER, 12)) then
        player:completeQuest(JEUNO, TO_KILL_MOCKING_BIRDS);
    end
end

-- To Kill Mocking Birds: the scene in Castle Oztroja and the return to Lower Jeuno.
-- Returns the cutscene to play on zone in, or nil.
function mockingBirdsOnZoneIn(player)
    local scene = player:getVar(SCENE_VAR);
    if (ENABLE_ROE ~= 1) then
        return nil;
    elseif (scene == 1 and player:getZoneID() == 151) then
        return 99;
    elseif (scene == 2 and player:getZoneID() == 245) then
        return 20052;
    end
    return nil;
end

-- The client waits for these values in both scenes
function mockingBirdsOnEventUpdate(player, csid)
    if (csid == 99 and player:getVar(SCENE_VAR) == 1) then
        player:updateEvent(75, 0, 2964, -1, -1, -1, 3, 4095);
    elseif (csid == 20052 and player:getVar(SCENE_VAR) == 2) then
        player:updateEvent(0, 1, 2964, 0, 66977791, 3854831, 4095, 128);
    end
end

function mockingBirdsOnEventFinish(player, csid)
    if (csid == 99 and player:getVar(SCENE_VAR) == 1) then
        player:setVar(SCENE_VAR, 2);
        player:setPos(-44.371, 0, -49.352, 124, 245);
    elseif (csid == 20052 and player:getVar(SCENE_VAR) == 2) then
        player:setVar(SCENE_VAR, 0);
        player:addQuest(JEUNO, TO_KILL_MOCKING_BIRDS);
        player:messageSpecial(MSG_NEW_OBJECTIVE);
    end
end

function nantotoOnTrigger(player)
    if (ENABLE_ROE ~= 1) then
        return;
    end

    local status = player:getQuestStatus(JEUNO, TELEPORTS_BY_TWILIGHT);

    if (status == QUEST_COMPLETED) then
        laterQuestsOnTrigger(player);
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
    else
        laterQuestsOnEventFinish(player, npc, csid, option);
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
