-----------------------------------
-- Chocobo digging
-- Rules follow LandSandBoat's chocobo_digging/logic.lua. Loot is in chocobo_digging_data.lua.
-- Not ported yet: personal (raised) chocobo stats and abilities, so BURROW and BORE
-- entries are in the data but never rolled.
-----------------------------------
package.loaded["scripts/globals/chocobo_digging_data"] = nil;

require("scripts/globals/status");
require("scripts/globals/utils");
require("scripts/globals/settings");
require("scripts/globals/chocobo_digging_data");

local FATIGUE_LIMIT = 100;    -- successful digs per Japanese day
local MIN_MOVE      = 5;      -- yalms required between digs
local POS_BIAS      = 100000; -- local vars are unsigned

local oreZones =
{
    [102] = true, -- La_Theine_Plateau
    [104] = true, -- Jugner_Forest
    [105] = true, -- Batallia_Downs
    [108] = true, -- Konschtat_Highlands
    [109] = true, -- Pashhow_Marshlands
    [110] = true, -- Rolanberry_Fields
    [117] = true, -- Tahrongi_Canyon
    [119] = true, -- Meriphataud_Mountains
    [120] = true, -- Sauromugue_Champaign
};

-- weather id -> crystal or cluster
local weatherItems =
{
    [4]  = 4096, [5]  = 4104, -- fire
    [6]  = 4101, [7]  = 4109, -- water
    [8]  = 4099, [9]  = 4107, -- earth
    [10] = 4098, [11] = 4106, -- wind
    [12] = 4097, [13] = 4105, -- ice
    [14] = 4100, [15] = 4108, -- lightning
    [16] = 4102, [17] = 4110, -- light
    [18] = 4103, [19] = 4111, -- dark
};

-- VanadielDayElement() -> { colored rock, elemental ore }
local dayItems =
{
    [0] = {  769, 1255 }, -- fire
    [1] = {  771, 1258 }, -- earth
    [2] = {  770, 1260 }, -- water
    [3] = {  772, 1257 }, -- wind
    [4] = {  773, 1256 }, -- ice
    [5] = {  774, 1259 }, -- lightning
    [6] = {  776, 1261 }, -- light
    [7] = {  775, 1262 }, -- dark
};

-- JST has no daylight saving, so the day number is a fixed offset from UTC.
local function jstDay()
    return math.floor((os.time() + 32400) / 86400);
end;

-- Digging skill is kept in tenths (0-1000); the rank is also mirrored to char_skills.
local function getDigSkill(player)
    local skill = player:getVar('[DIG]Skill');
    if (skill == 0) then
        skill = player:getSkillRank(SKILL_DIG) * 100; -- carry over an existing rank
    end
    return skill;
end;

local function getDigCount(player)
    if (player:getVar('[DIG]DigDay') ~= jstDay()) then
        return 0;
    end
    return player:getVar('[DIG]DigCount');
end;

local function canDig(player)
    local rank = math.floor(getDigSkill(player) / 100);
    local zoneReady = player:getVar('[DIG]ZoneInTime') + utils.clamp(60 - rank * 5, 10, 60);
    local digReady  = player:getLocalVar('[DIG]LastDigTime') + utils.clamp(15 - rank * 5, 3, 16);

    return os.time() >= math.max(zoneReady, digReady);
end;

local function trySkillUp(player)
    local skill = getDigSkill(player);
    local rank  = math.floor(skill / 100);

    if (skill < 1000 and math.random(1, 100) <= 15) then
        skill = skill + 1;
        player:setVar('[DIG]Skill', skill);

        if (math.floor(skill / 100) > rank) then
            player:setSkillRank(SKILL_DIG, math.floor(skill / 100));
        end
    end
end;

-- moon 50 makes finds harder, new and full moon make them easier
local function moonRoll(multiplier)
    return utils.clamp(math.floor(math.random(1, 1000) * multiplier), 1, 1000);
end;

local function rollLayer(player, zoneData, layer)
    local pool       = {};
    local moon       = VanadielMoonPhase();
    local multiplier = 1.5 - math.abs(moon - 50) / 50;
    local rank       = math.floor(getDigSkill(player) / 100);

    for _, entry in ipairs(zoneData[layer] or {}) do
        if (moonRoll(multiplier) <= entry[2] and rank >= entry[3]) then
            table.insert(pool, entry[1]);
        end
    end

    -- only zones with a regular table get crystals, rocks and ores
    if (layer == CHOCOBO_DIG_LAYER.REGULAR and zoneData[layer]) then
        local weather = player:getWeather();
        local day     = dayItems[VanadielDayElement()];

        if (moonRoll(multiplier) <= 100 and weatherItems[weather]) then
            table.insert(pool, weatherItems[weather]);
        end

        if (moonRoll(multiplier) <= 50 and rank >= 3) then
            table.insert(pool, day[1]);
        end

        if (moonRoll(multiplier) <= 100 and rank >= 6 and oreZones[player:getZoneID()] and
            weatherItems[weather] and moon >= 7 and moon <= 21) then
            table.insert(pool, day[2]);
        end
    end

    if (#pool == 0) then
        return 0;
    end

    return pool[math.random(1, #pool)];
end;

local function movedSinceLastDig(player)
    local x = player:getLocalVar('[DIG]LastX');
    local z = player:getLocalVar('[DIG]LastZ');

    if (x == 0) then
        return true;
    end

    local dx = player:getXPos() - (x - POS_BIAS);
    local dz = player:getZPos() - (z - POS_BIAS);

    return dx * dx + dz * dz >= MIN_MOVE * MIN_MOVE;
end;

-- Called from a zone's onZoneIn. A char var, because the server clears local vars after onZoneIn.
function chocoboDigZoneIn(player)
    player:setVar('[DIG]ZoneInTime', os.time());
end;

-- messageArray = { DIG_THROW_AWAY, FIND_NOTHING, ITEM_OBTAINED } of the calling zone
function chocoboDig(player, precheck, messageArray)
    if (precheck) then
        return canDig(player);
    end

    local zoneData = CHOCOBO_DIG_DATA[player:getZoneID()];
    local digCount = getDigCount(player);
    local tired    = DIG_FATIGUE ~= 0 and digCount >= FATIGUE_LIMIT;
    local moved    = movedSinceLastDig(player);

    player:setLocalVar('[DIG]LastDigTime', os.time());

    if (moved) then
        player:setLocalVar('[DIG]LastX', math.floor(player:getXPos() + POS_BIAS));
        player:setLocalVar('[DIG]LastZ', math.floor(player:getZPos() + POS_BIAS));
    end

    local itemId = 0;

    if (zoneData and moved and not tired) then
        itemId = rollLayer(player, zoneData, CHOCOBO_DIG_LAYER.TREASURE);

        if (itemId == 0) then
            itemId = rollLayer(player, zoneData, CHOCOBO_DIG_LAYER.REGULAR);
        end
    end

    if (itemId == 0) then
        player:messageText(player, messageArray[2]);
        return true;
    end

    trySkillUp(player);

    if (player:addItem(itemId)) then
        player:messageSpecial(messageArray[3], itemId);
    else
        player:messageSpecial(messageArray[1], itemId);
    end

    player:setVar('[DIG]DigDay', jstDay());
    player:setVar('[DIG]DigCount', digCount + 1);

    return true;
end;
