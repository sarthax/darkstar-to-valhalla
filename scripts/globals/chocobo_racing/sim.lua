-- Standalone LuaJIT adapter for the pinned LandSandBoat simulator.
local bit = require('bit')
local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local modulus = 2147483647
local sim = {}

local function integer(value, low, high, field)
    assert(type(value) == 'number' and value >= low and value <= high and value % 1 == 0,
        ('%s must be an integer in [%d, %d]'):format(field, low, high))
    return value
end

local function randomSource(seed)
    local state = integer(seed, 1, modulus - 1, 'seed')
    local draws = 0
    local function unit()
        state = state * 48271 % modulus
        draws = draws + 1
        return state / modulus
    end
    local function uniform(low, high)
        return low + math.floor(unit() * (high - low + 1))
    end
    local function normal(mean, deviation)
        return mean + deviation * math.sqrt(-2 * math.log(unit())) * math.cos(2 * math.pi * unit())
    end
    return uniform, normal, function() return draws end
end

local function upstream(seed)
    local uniform, normal, draws = randomSource(seed)
    local env = {
        xi = {
            weather = { SUNSHINE = 1, RAIN = 6 },
            chocoboRaising = {
                ability = { GALLOP = 1, CANTER = 2, AUTO_REGEN = 5 },
                weather = { RAINY = 2 },
            },
        },
        bit = bit,
        math = setmetatable({ randomInt = uniform, randomNormal = normal }, { __index = math }),
        ipairs = ipairs,
        table = table,
    }
    env.utils = {
        clamp = function(value, low, high) return math.min(math.max(value, low), high) end,
        range = function(low, high)
            local values = {}
            for i = low, high do
                values[#values + 1] = i
            end
            return values
        end,
        shuffle = function(values)
            local shuffled = {}
            for _, value in ipairs(values) do
                table.insert(shuffled, uniform(1, #shuffled + 1), value)
            end
            return shuffled
        end,
        randomEntry = function(values) return values[uniform(1, #values)] end,
    }
    env.switch = function(value)
        return {
            caseof = function(_, cases)
                local action = cases[value]
                if action then
                    action()
                end
            end,
        }
    end
    for _, file in ipairs({ 'chocobo_racing', 'simulator_rules', 'simulator' }) do
        setfenv(assert(loadfile(dir .. 'upstream/' .. file .. '.lua')), env)()
    end
    return env.xi.chocoboRacing, draws
end

function sim.run(input)
    assert(type(input) == 'table', 'race input must be a table')
    local raceId = integer(input.raceId, 0, 4294967295, 'raceId')
    local seed = integer(input.seed, 1, modulus - 1, 'seed')
    assert(input.weather == 1 or input.weather == 6, 'weather must be Sunshine (1) or Rain (6)')
    assert(type(input.chocobos) == 'table', 'chocobos must be an array')
    local count = 0
    for lane in pairs(input.chocobos) do
        integer(lane, 1, 8, 'lane')
        count = count + 1
    end
    assert(count > 0, 'race requires at least one chocobo')

    local race = { raceId = raceId, seed = seed, weather = input.weather, chocobos = {} }
    for lane = 1, count do
        local bird = input.chocobos[lane]
        assert(type(bird) == 'table' and type(bird.stats) == 'table', 'each lane requires a racer and stats')
        local stats = {}
        for _, stat in ipairs({ 'str', 'end', 'dsc', 'rcp' }) do
            stats[stat] = integer(bird.stats[stat], 0, 255, stat)
        end
        race.chocobos[lane] = {
            stats = stats,
            ability1 = integer(bird.ability1, 0, 6, 'ability1'),
            ability2 = integer(bird.ability2, 0, 6, 'ability2'),
            orders = integer(bird.orders, 0, 2, 'orders'),
            item = integer(bird.item, 0, 9, 'item'),
            weather = integer(bird.weather, 0, 10, 'weather preference'),
        }
    end

    local racing, draws = upstream(seed)
    local samples = {}
    local previous = {}
    racing.simulator.run(race, function(section, state, advance)
        local sample = {}
        for lane, distance in ipairs(state.distances) do
            sample[lane] = {
                distance = distance,
                netAdvance = distance - (previous[lane] or 0),
                runningAdvance = advance and advance[lane],
                stamina = state.stamina[lane],
                startingStamina = state.startStamina[lane],
                easedOff = state.easedOff[lane] == true,
            }
            previous[lane] = distance
        end
        samples[section] = sample
    end)
    race.finishOrder = {}
    for lane, place in ipairs(race.places) do
        race.finishOrder[place + 1] = lane
    end
    race.diagnostics = { samples = samples, randomDraws = draws() }
    return race
end

-- Synthetic coverage input, deliberately independent of upstream Circuit field balance.
function sim.synthetic(seed, count)
    local uniform = randomSource(seed)
    local race = { raceId = seed, seed = seed, weather = seed % 2 == 0 and 6 or 1, chocobos = {} }
    for lane = 1, integer(count, 1, 8, 'racer count') do
        race.chocobos[lane] = {
            stats = {
                str = uniform(0, 255), ['end'] = uniform(0, 255),
                dsc = uniform(0, 255), rcp = uniform(0, 255),
            },
            orders = (lane - 1) % 3,
            item = uniform(0, 9),
            weather = uniform(0, 10),
            ability1 = uniform(0, 6),
            ability2 = uniform(0, 6),
        }
    end
    return race
end

return sim
