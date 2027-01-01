-----------------------------------
-- Chocobo digging
-- Rules follow LandSandBoat's chocobo_digging/logic.lua. Loot is in chocobo_digging_data.lua.
-- A registered (raised) chocobo, ridden with the Chocobo Whistle, adds:
--   endurance   more digs before fatigue
--   receptivity better odds on rare items
--   discernment a chance to leave the Gysahl Greens
--   abilities   Burrow and Bore roll their own layers, Treasure Finder retries an empty dig
-- LSB's digging gear mods and its greens / skill-up chat messages are not ported.
-----------------------------------
package.loaded["scripts/globals/chocobo_digging_data"] = nil;

require("scripts/globals/status");
require("scripts/globals/utils");
require("scripts/globals/settings");
require("scripts/globals/chocobo_digging_data");

local FATIGUE_LIMIT = 100;    -- successful digs per Japanese day
local MIN_MOVE      = 5;      -- yalms required between digs
local POS_BIAS      = 100000; -- local vars are unsigned

local GYSAHL_GREENS   = 4545;
local PERSONAL_FLAG   = 0x40; -- mounted effect subpower set by the Chocobo Whistle
local BURROW          = 3;
local BORE            = 4;
local TREASURE_FINDER = 6;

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

-- nil for a rental
local function personalChocobo(player)
    local mount = player:getStatusEffect(EFFECT_MOUNTED);

    if (mount == nil or mount:getPower() ~= 0 or math.floor(mount:getSubPower() / PERSONAL_FLAG) % 2 == 0 or
        player:getFieldChocobo() == nil) then
        return nil;
    end

    local data = player:getChocoboUserData();

    return {
        endurance   = data.registeredEndurance,
        discernment = data.registeredDiscernment,
        receptivity = data.registeredReceptivity,
        abilities   = { data.registeredAbility1, data.registeredAbility2 },
    };
end;

local function hasAbility(chocobo, ability)
    return chocobo ~= nil and (chocobo.abilities[1] == ability or chocobo.abilities[2] == ability);
end;

local function statRank(value)
    return math.min(7, math.floor(value / 32));
end;

local function rollLayer(player, zoneData, layer, chocobo)
    local pool       = {};
    local moon       = VanadielMoonPhase();
    local multiplier = 1.5 - math.abs(moon - 50) / 50;
    local rank       = math.floor(getDigSkill(player) / 100);

    local rare = 1 + (chocobo and statRank(chocobo.receptivity) * 0.05 or 0);

    for _, entry in ipairs(zoneData[layer] or {}) do
        local rate = entry[2];

        if (rate < 100) then
            rate = math.floor(rate * rare);
        end

        if (moonRoll(multiplier) <= rate and rank >= entry[3]) then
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
    local chocobo  = personalChocobo(player);
    local digCount = getDigCount(player);
    local limit    = FATIGUE_LIMIT;

    if (chocobo) then
        limit = limit + math.min(math.floor(chocobo.endurance / 2), 100);
    end

    local tired = DIG_FATIGUE ~= 0 and digCount >= limit;
    local moved = movedSinceLastDig(player);

    player:setLocalVar('[DIG]LastDigTime', os.time());

    if (moved) then
        player:setLocalVar('[DIG]LastX', math.floor(player:getXPos() + POS_BIAS));
        player:setLocalVar('[DIG]LastZ', math.floor(player:getZPos() + POS_BIAS));
    end

    if (not (zoneData and moved and not tired)) then
        player:messageText(player, messageArray[2]);
        return true;
    end

    -- the server has already taken the greens, so hand them back
    if (chocobo and math.random(1, 100) <= (statRank(chocobo.discernment) - 1) * 5) then
        player:addItem(GYSAHL_GREENS, true);
    end

    local found = 0;

    local function obtain(itemId)
        if (itemId == 0) then
            return false;
        end

        found = found + 1;
        trySkillUp(player);

        if (player:addItem(itemId)) then
            player:messageSpecial(messageArray[3], itemId);
        else
            player:messageSpecial(messageArray[1], itemId);
        end

        return true;
    end;

    local function dig(layer)
        return obtain(rollLayer(player, zoneData, layer, chocobo));
    end;

    -- a treasure find replaces the other layers
    if (not dig(CHOCOBO_DIG_LAYER.TREASURE)) then
        dig(CHOCOBO_DIG_LAYER.REGULAR);

        if (hasAbility(chocobo, BURROW)) then
            dig(CHOCOBO_DIG_LAYER.BURROW);
        end

        if (hasAbility(chocobo, BORE)) then
            dig(CHOCOBO_DIG_LAYER.BORE);
        end

        if (found == 0 and hasAbility(chocobo, TREASURE_FINDER)) then
            dig(CHOCOBO_DIG_LAYER.REGULAR);
        end
    end

    if (found == 0) then
        player:messageText(player, messageArray[2]);
        return true;
    end

    player:setVar('[DIG]DigDay', jstDay());
    player:setVar('[DIG]DigCount', digCount + 1);

    return true;
end;
