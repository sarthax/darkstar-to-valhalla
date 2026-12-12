-- Adapted from LandSandBoat contributors' field.lua and race.lua (GNU GPL).
-- Pin: 0e8e276fd77cb84387d2706c7b8729290aa57edc. See README.md for changes and attribution.
local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local common = dofile(dir .. 'common.lua')
local order = common.racing.order
local item = common.racing.sectionEvent
local jockey = common.racing.jockeySize

-- Subset of the pinned Raising and weather enums used by the offline field.
local color = { YELLOW = 0, BLACK = 1, BLUE = 2, RED = 3, GREEN = 4 }
local weather = { CLEAR = 0, HOT_SUNNY = 1, RAINY = 2, SANDSTORMS = 3, WINDY = 4, SNOWY = 5, THUNDERSTORM = 6 }
local gender = { MALE = 0, FEMALE = 1 }
local ability = { NONE = 0, GALLOP = 1, CANTER = 2, AUTO_REGEN = 5, TREASURE_FINDER = 6 }
local temperament = { VERY_EASYGOING = 0, ENIGMATIC = 4 }
local raceWeather = { SUNSHINE = 1, RAIN = 6 }

local templates =
{
    { orders = order.SPRINT,      item = item.SHADOW_APPLE,   stats = { str = 255, ['end'] = 255, dsc =   0, rcp =   0 } },
    { orders = order.KEEP_PACE,   item = item.SPEED_APPLE,    stats = { str = 128, ['end'] = 192, dsc = 160, rcp = 160 } },
    { orders = order.KEEP_PACE,   item = item.STAMINA_APPLE,  stats = { str = 192, ['end'] = 128, dsc = 192, rcp = 128 } },
    { orders = order.KEEP_PACE,   item = item.PEPPER_BISCUIT, stats = { str = 224, ['end'] = 192, dsc =  96, rcp = 128 } },
    { orders = order.KEEP_PACE,   item = item.FIRE_BISCUIT,   stats = { str = 128, ['end'] =  96, dsc = 224, rcp = 192 } },
    { orders = order.FINAL_SPURT, item = item.SPEED_APPLE,    stats = { str = 255, ['end'] = 255, dsc = 128, rcp =   0 } },
    { orders = order.FINAL_SPURT, item = item.GYSAHL_BOMB,    stats = { str = 192, ['end'] =   0, dsc = 192, rcp = 255 } },
    { orders = order.FINAL_SPURT, item = item.GYSAHL_BOMB,    stats = { str = 255, ['end'] = 255, dsc =  64, rcp =  64 } },
}

local colorOdds =
{
    { color.YELLOW, 41 }, { color.BLACK, 25 }, { color.BLUE, 12 }, { color.RED, 13 }, { color.GREEN, 9 },
}

local weatherOdds =
{
    { weather.CLEAR, 57 }, { weather.RAINY, 34 }, { weather.HOT_SUNNY, 2 }, { weather.SANDSTORMS, 2 },
    { weather.WINDY, 2 }, { weather.SNOWY, 2 }, { weather.THUNDERSTORM, 1 },
}

local stars =
{
    SHILVER_CHARIOT =
    {
        name = 'ShilverChariot', orders = order.SPRINT, item = item.SHADOW_APPLE,
        weather = weather.CLEAR, color = color.RED, gender = gender.MALE, size = jockey.HUME_M,
        ability1 = ability.GALLOP, ability2 = ability.AUTO_REGEN, temperament = temperament.VERY_EASYGOING,
        stats = { str = 191, ['end'] = 200, dsc = 100, rcp = 150 },
    },
    LUNAR_HARVESTER =
    {
        name = 'LunarHarvester', orders = order.KEEP_PACE, item = item.STAMINA_APPLE,
        weather = weather.CLEAR, color = color.GREEN, gender = gender.FEMALE, size = jockey.HUME_M,
        ability1 = ability.CANTER, ability2 = ability.AUTO_REGEN, temperament = temperament.VERY_EASYGOING,
        stats = { str = 200, ['end'] = 190, dsc = 151, rcp = 100 },
    },
    MEGA_FLARE =
    {
        name = 'MegaFlare', orders = order.FINAL_SPURT, item = item.GYSAHL_BOMB,
        weather = weather.CLEAR, color = color.BLUE, gender = gender.MALE, size = jockey.HUME_M,
        ability1 = ability.GALLOP, ability2 = ability.CANTER, temperament = temperament.VERY_EASYGOING,
        stats = { str = 194, ['end'] = 195, dsc = 124, rcp = 124 },
    },
}

local starCycle =
{
    [2] = { stars.SHILVER_CHARIOT },
    [3] = { stars.MEGA_FLARE, stars.LUNAR_HARVESTER },
    [6] = { stars.SHILVER_CHARIOT },
    [7] = { stars.MEGA_FLARE, stars.LUNAR_HARVESTER },
}

local reserved = {}
for _, bird in pairs(stars) do
    reserved[bird.name] = true
end

local names = {}
local namesEnv = {}
setfenv(assert(loadfile(dir .. '../../../scripts/globals/chocobo_raising_names.lua')), namesEnv)()
for id = 12, 830 do
    local name = namesEnv.CHOCOBO_NAMES[id]
    if name and not reserved[name] then
        names[#names + 1] = name
        reserved[name] = true
    end
end

local autoRacers = 8 -- Pinned simulator_rules.lua, field.autoRacers.
assert(#names >= autoRacers, 'not enough eligible chocobo names')

local function rollOdds(draw, odds)
    local roll = draw(1, 100)
    for _, entry in ipairs(odds) do
        roll = roll - entry[2]
        if roll <= 0 then
            return entry[1]
        end
    end
    return odds[#odds][1]
end

local field = {}

function field.generate(raceNo, seed)
    common.integer(raceNo, -2^42, 2^42, 'race number')
    local state = common.integer(seed, 1, common.seedMax, 'field seed')
    local modulus = common.seedMax + 1
    local function draw(low, high)
        state = state * 48271 % modulus
        return low + math.floor(state / modulus * (high - low + 1))
    end

    local result = { weather = draw(1, 100) <= 42 and raceWeather.RAIN or raceWeather.SUNSHINE, chocobos = {} }
    local nameIndices = {}
    for lane = 1, autoRacers do
        local template = templates[draw(1, #templates)]
        local scale = 1000
        local roll = draw(1, 100)
        if roll <= 1 then
            scale = draw(645, 830)
        elseif roll <= 14 then
            scale = draw(990, 1030)
        end

        local ability1 = ability.NONE
        local ability2 = ability.NONE
        if draw(1, 100) > 34 then
            ability1 = draw(ability.GALLOP, ability.TREASURE_FINDER)
            if draw(1, 100) <= 23 then
                ability2 = draw(ability.GALLOP, ability.TREASURE_FINDER)
                if ability2 == ability1 then
                    -- Upstream keeps duplicate Gallop; its effect is unresolved.
                    ability2 = ability.GALLOP
                end
            end
        end

        local stats = {}
        for _, stat in ipairs({ 'str', 'end', 'dsc', 'rcp' }) do
            stats[stat] = math.min(math.floor(template.stats[stat] * scale / 1000), 255)
        end

        -- Partial Fisher-Yates over indices, with one draw per lane and no retries.
        local pick = draw(lane, #names)
        local name = names[nameIndices[pick] or pick]
        nameIndices[pick] = nameIndices[lane] or lane

        result.chocobos[lane] =
        {
            name = name, orders = template.orders, item = template.item,
            weather = rollOdds(draw, weatherOdds), color = rollOdds(draw, colorOdds),
            gender = draw(gender.MALE, gender.FEMALE), size = draw(jockey.HUME_M, jockey.HUME_F),
            ability1 = ability1, ability2 = ability2,
            temperament = draw(temperament.VERY_EASYGOING, temperament.ENIGMATIC), stats = stats,
        }
    end

    for lane, star in ipairs(starCycle[raceNo % 8] or {}) do
        if draw(1, 100) <= 31 then
            result.chocobos[lane] = common.copy(star)
        end
    end
    return result
end

return field
