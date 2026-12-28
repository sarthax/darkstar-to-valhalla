-- Grandstand spectator playback for the recurring races: the six 0x069 frames and the callback values, bound to one race.
-- The byte layout is the offline writer's (tools/chocobo-racing-packet-prep/serialize.py, from LandSandBoat 0e8e276fd7,
-- GNU GPL); test_playback.py checks this file against it byte for byte. Nothing here has been seen on a retail client:
-- see docs/slices/chocobo-racing/PLAYBACK-ACCEPTANCE.md. The result inside the frames is the client's own copy of the race;
-- betting for this race closed before the race started, and every public answer (boards, command, tickets) still waits
-- for the completed result.
local bit = require('bit')

local M = {}
M.SHOWING = -5

local function byte(value)
    return string.char(value % 256)
end

local function u32(value)
    return byte(value) .. byte(math.floor(value / 256)) .. byte(math.floor(value / 65536)) .. byte(math.floor(value / 16777216))
end

local function nibbles(values)
    local lanes = {}
    for i = 1, 8 do lanes[i] = values[i] or 0 end
    local out = {}
    for i = 1, 8, 2 do out[#out + 1] = byte(lanes[i] + lanes[i + 1] * 16) end
    return table.concat(out)
end

local function entrant(bird)
    local appearance = bit.bor(bit.lshift(bird.ability1, 9), bit.lshift(bird.ability2, 13), bit.lshift(bird.temperament, 17),
        bit.lshift(bird.weather, 20), bit.lshift(bird.gender, 24), bit.lshift(bird.color, 25), bit.lshift(bird.size, 28))
    return byte(bird.orders + bird.item * 16) .. '\0\0\0' .. byte(bird.stats.str) .. byte(bird.stats['end'])
        .. byte(bird.stats.dsc) .. byte(bird.stats.rcp) .. u32(appearance % 4294967296)
end

local function keyframe(section)
    local trigger = section.trigger
    local tail = '\0\0\0\0'
    if trigger then
        tail = byte(trigger.user or 0) .. byte(trigger.targets or 0) .. byte(trigger.param or 0) .. byte(trigger.type)
    end
    return nibbles(section['from']) .. nibbles(section.to) .. tail
end

local function frame(mode, payload, index)
    local head = '\105\100\0\0' .. byte(mode) .. byte(index or 0) .. byte(#payload) .. '\0'
    return head .. payload .. string.rep('\0', 200 - #head - #payload)
end

-- field: published entrants; result: the committed simulator result; counter: attendant color 0-3
-- Weather the race viewing is told. A rainy viewing left the client's rain running until the player zoned, so every
-- viewing is shown dry (1, sunshine). The simulation and the betting boards still use field.weather.
local VIEW_WEATHER = 1

function M.frames(field, result, counter)
    assert(#field.chocobos == 8 and #result.sections == 32, 'full field and 32 sections required')
    local birds, keys = {}, {}
    for lane = 1, 8 do birds[lane] = entrant(field.chocobos[lane]) end
    for index = 1, 32 do keys[index] = keyframe(result.sections[index]) end
    local places = {}
    for lane = 1, 8 do places[lane] = result.places[lane] end
    return {
        frame(1, u32(VIEW_WEATHER * 32 + 8) .. u32(2147483648 + counter)),
        frame(2, table.concat(birds)),
        frame(3, table.concat(keys, '', 1, 16), 0),
        frame(3, table.concat(keys, '', 17, 32), 16),
        frame(4, nibbles(places)),
        frame(5, ''),
    }
end

-- each chocobo's 0-based place in 4 bits, chocobo 1 in the lowest
function M.resultWord(places)
    local word = 0
    for lane = 8, 1, -1 do word = word * 16 + places[lane] end
    return word
end

-- the higher 0-based lane of the first two finishers
function M.topLane(places)
    local top = 0
    for lane = 1, 8 do
        if places[lane] <= 1 then top = lane - 1 end
    end
    return top
end

-- Meaning unknown upstream ("reproduces observed distribution in captures"): line 0-15, +64 in 41% of races, step 3/4/5 at
-- 73/22/5 percent. Here the draw is derived from the race number and the simulator seed, so a repeat session of the
-- same race is identical and nothing is random.
function M.intro(raceNo, simulatorSeed)
    local state = (raceNo * 2654435761 + simulatorSeed * 40503) % 4294967296
    local function roll(limit)
        state = (state * 1664525 + 1013904223) % 4294967296
        return math.floor(state / 65536) % limit
    end
    local line = roll(16)
    local variant = roll(100) < 41 and 64 or 0
    local draw = roll(100)
    local step = draw < 73 and 3 or (draw < 95 and 4 or 5)
    return { line + variant, (line + step) % 16 + variant }
end

-- everything the native session needs, copied once so later callbacks cannot read another race
function M.session(race, field, result, payout, simulatorSeed)
    local names = {}
    for lane = 1, 8 do names[lane] = field.chocobos[lane].name:sub(1, 15) end
    return {
        displayId = race.displayId,
        counter = race.color,
        result = M.resultWord(result.places),
        topLane = M.topLane(result.places),
        payout = payout or 0,
        intro = M.intro(race.raceNo, simulatorSeed),
        frames = M.frames(field, result, race.color),
        names = names,
    }
end

return M
