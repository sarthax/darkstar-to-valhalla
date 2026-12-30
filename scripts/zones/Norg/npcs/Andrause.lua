-----------------------------------
-- Area: Norg
-- NPC: Andrause
-- Mission: ASA - ENEMY_OF_THE_EMPIRE_I
-- !pos 22.729 -5.135 18.513 252
--
-- LSB ee1f794: missions/asa/05_Enemy_Of_The_Empire_I.lua
-- Trades require soul_plate exData signature == assigned mobList[*][2].
-- Unmatched plates get CS 242 and never award BLACK_BOOK.
-----------------------------------
package.loaded["scripts/zones/Norg/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Norg/TextIDs");
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/missions");

local SOUL_PLATE       = 2477;
local SOULTRAPPER      = 18721;
local BLANK_SOUL_PLATE = 18722;

-- Display name, soultrapper signature (LSB mobList).
local mobList =
{
    { "Bigclaw",          "Bigclaw"         },
    { "Brook Sahagin",    "BrookSahagin"    },
    { "Riparian Sahagin", "RiparianSahagin" },
    { "Rivulet Sahagin",  "RivuletSahagin"  },
    { "Royal Leech",      "RoyalLeech"      },
    { "Undead Bats",      "UndeadBats"      },
    { "Grotto Pugil",     "GrottoPugil"     },
    { "Sea Bonze",        "SeaBonze"        },
    { "Blubber Eyes",     "BlubberEyes"     },
    { "Bog Sahagin",      "BogSahagin"      },
    { "Marsh Sahagin",    "MarshSahagin"    },
    { "Rock Crab",        "RockCrab"        },
    { "Razorjaw Pugil",   "RazorjawPugil"   },
    { "Sahagin Parasite", "SahaginParasite" },
    { "Swamp Sahagin",    "SwampSahagin"    },
    { "Devil Manta",      "DevilManta"      },
    { "Dire Bat",         "DireBat"         },
    { "Lagoon Sahagin",   "LagoonSahagin"   },
    { "Delta Sahagin",    "DeltaSahagin"    },
    { "Coastal Sahagin",  "CoastalSahagin"  },
    { "Mousse",           "Mousse"          },
    { "Robber Crab",      "RobberCrab"      },
    { "Shore Sahagin",    "ShoreSahagin"    },
};

local mobVars = { "AsaEmpireMob1", "AsaEmpireMob2", "AsaEmpireMob3" };

local function jstMidnight()
    local now = os.time();
    local jst = now + 9 * 3600;
    local day = math.floor(jst / 86400);
    return (day + 1) * 86400 - 9 * 3600;
end

local function onMissionOrLater(player)
    local current = player:getCurrentMission(ASA);
    return current == ENEMY_OF_THE_EMPIRE_I
        or current > ENEMY_OF_THE_EMPIRE_I
        or player:hasCompletedMission(ASA, ENEMY_OF_THE_EMPIRE_I);
end

local function remainingNames(player, skipSlot)
    local names = {};
    local i;
    for i = 1, 3 do
        local index = player:getVar(mobVars[i]);
        if (index ~= 0 and index ~= 99 and i ~= skipSlot) then
            table.insert(names, mobList[index][1]);
        end
    end
    return names;
end

local function padNames(names)
    local padded = {};
    local i;
    for i = 1, 3 do
        if (#names == 0) then
            padded[i] = "";
        else
            padded[i] = names[math.min(i, #names)];
        end
    end
    return padded;
end

local function uniquePicks(count, maxN)
    local used = {};
    local picks = {};
    while (#picks < count) do
        local n = math.random(1, maxN);
        if (used[n] == nil) then
            used[n] = true;
            table.insert(picks, n);
        end
    end
    return picks;
end

-- LSB UnpackSoultrapperName (utils.cpp): 7-bit packed name in first 14 exData bytes.
local function unpackSoultrapperName(exdata)
    if (exdata == nil) then
        return "";
    end

    local bufSize = 14;
    local output = "";
    local bitsLeft = 0;
    local byte = 0;
    local pos = 0;

    while true do
        local c = 0;
        local bitNum;
        for bitNum = 6, 0, -1 do
            if (bitsLeft == 0) then
                if (pos >= bufSize) then
                    return output;
                end
                pos = pos + 1;
                byte = exdata[pos] or 0;
                bitsLeft = 8;
            end

            if (bit.band(byte, 0x80) ~= 0) then
                c = bit.bor(c, bit.lshift(1, bitNum));
            end

            byte = bit.band(bit.lshift(byte, 1), 0xFF);
            bitsLeft = bitsLeft - 1;
        end

        if (c < 48 or c > 122) then -- '0' .. 'z'
            break;
        end

        output = output .. string.char(c);
    end

    return output;
end

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (ENABLE_ASA ~= 1 or not onMissionOrLater(player)) then
        return;
    end

    if (player:getVar("AsaEmpireMob1") == 0) then
        return;
    end

    player:setLocalVar("AsaSoulPlatePending", 0);

    if (trade:getItemCount() ~= 1 or not trade:hasItemQty(SOUL_PLATE, 1)) then
        return;
    end

    local item = trade:getItem(0);
    if (item == nil) then
        return;
    end

    local signature = unpackSoultrapperName(item:getExData());
    local pending = 0;
    local matchedIndex = 0;
    local i;
    for i = 1, 3 do
        local index = player:getVar(mobVars[i]);
        if (index ~= 0 and index ~= 99 and mobList[index][2] == signature) then
            pending = i;
            matchedIndex = index;
            break;
        end
    end

    if (pending == 0) then
        -- LSB: unmatched plate → CS 242, no progress / no BLACK_BOOK
        player:startEvent(242);
        return;
    end

    player:setLocalVar("AsaSoulPlatePending", pending);

    local nameList = { mobList[matchedIndex][1] };
    local remaining = remainingNames(player, pending);
    local r;
    for r = 1, #remaining do
        table.insert(nameList, remaining[r]);
    end

    local names = padNames(nameList);
    player:startEventString(241, names[1], names[2], names[3], "",
        player:hasCompletedMission(ASA, ENEMY_OF_THE_EMPIRE_I) and 1 or 0);
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (ENABLE_ASA ~= 1 or not onMissionOrLater(player)) then
        return;
    end

    if (player:hasKeyItem(BLACK_BOOK)) then
        player:startEvent(240);
        return;
    end

    player:setLocalVar("AsaSoulPlatePending", 0);

    if (player:getVar("AsaEmpireMob1") == 0) then
        local picks = uniquePicks(3, #mobList);
        player:setVar("AsaEmpireMob1", picks[1]);
        player:setVar("AsaEmpireMob2", picks[2]);
        player:setVar("AsaEmpireMob3", picks[3]);
        player:setVar("AsaEmpirePlates", 0);

        player:startEventString(237, "", "", "", "",
            player:hasCompletedMission(ASA, ENEMY_OF_THE_EMPIRE_I) and 1 or 0,
            SOULTRAPPER, BLANK_SOUL_PLATE);
        return;
    end

    local names = padNames(remainingNames(player, 0));
    local left = 3 - player:getVar("AsaEmpirePlates");
    player:startEventString(238, names[1], names[2], names[3], "", left);
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- Options: 1 wanted mobs, 2 accept, 4 explain Soultrapper, 5 buy, 6 stock check
    -- CS 241: 7 opening, 8 plates left, 3 closing line
    if (csid == 237 or csid == 238) then
        if (option == 1) then
            local names = padNames(remainingNames(player, 0));
            player:updateEventString(names[1], names[2], names[3]);
            player:updateEvent(0, BLANK_SOUL_PLATE, SOUL_PLATE);
        elseif (option == 2) then
            player:updateEvent(
                player:hasCompletedMission(ASA, ENEMY_OF_THE_EMPIRE_I) and 1 or 0,
                SOULTRAPPER, BLANK_SOUL_PLATE);
        elseif (option == 4) then
            player:updateEvent(SOULTRAPPER, BLANK_SOUL_PLATE, SOUL_PLATE);
        elseif (option == 5) then
            local stockVar = player:getVar("AsaSoultrapperRestock");
            if (stockVar > os.time() or player:getGil() < 800) then
                player:updateEvent(0);
                return;
            end

            if (player:hasItem(SOULTRAPPER) or player:getFreeSlotsCount() < 2) then
                player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, SOULTRAPPER);
                player:updateEvent(SOULTRAPPER, SOULTRAPPER, BLANK_SOUL_PLATE, player:getGil());
                return;
            end

            player:addItem(SOULTRAPPER);
            player:messageSpecial(ITEM_OBTAINED, SOULTRAPPER);
            player:addItem(BLANK_SOUL_PLATE, 12);
            player:messageSpecial(ITEM_OBTAINED, BLANK_SOUL_PLATE);
            player:delGil(800);
            player:setVar("AsaSoultrapperRestock", jstMidnight());
            player:updateEvent(BLANK_SOUL_PLATE, 12);
        elseif (option == 6) then
            player:updateEvent(
                player:getVar("AsaSoultrapperRestock") > os.time() and 1 or 0,
                SOULTRAPPER, BLANK_SOUL_PLATE, player:getGil());
        end
    elseif (csid == 241) then
        local remaining = #remainingNames(player, player:getLocalVar("AsaSoulPlatePending")) + 1;
        if (option == 7) then
            player:updateEvent(player:hasCompletedMission(ASA, ENEMY_OF_THE_EMPIRE_I) and 1 or 0);
        elseif (option == 8) then
            player:updateEvent(0, remaining);
        elseif (option == 3) then
            player:updateEvent(math.random(1, 3));
        end
    end
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    if (csid == 241) then
        local pending = player:getLocalVar("AsaSoulPlatePending");
        if (pending == 0) then
            return;
        end

        player:setLocalVar("AsaSoulPlatePending", 0);
        player:tradeComplete();

        player:setVar(mobVars[pending], 99);
        local plates = player:getVar("AsaEmpirePlates") + 1;
        player:setVar("AsaEmpirePlates", plates);

        if (plates >= 3) then
            local i;
            for i = 1, 3 do
                player:setVar(mobVars[i], 0);
            end
            player:setVar("AsaEmpirePlates", 0);
            player:addKeyItem(BLACK_BOOK);
            player:messageSpecial(KEYITEM_OBTAINED, BLACK_BOOK);
        end
    end
end;
