local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local sim = dofile(dir .. 'sim.lua')
local passed = 0

local function test(name, run)
    local ok, failure = pcall(run)
    assert(ok, name .. ': ' .. tostring(failure))
    passed = passed + 1
    print('PASS ' .. name)
end

local function equal(a, b)
    if type(a) ~= 'table' or type(b) ~= 'table' then
        return a == b
    end
    for key, value in pairs(a) do
        if not equal(value, b[key]) then
            return false
        end
    end
    for key in pairs(b) do
        if a[key] == nil then
            return false
        end
    end
    return true
end

local function fixture(count, value)
    local input = sim.synthetic(17, count)
    for _, bird in ipairs(input.chocobos) do
        bird.stats = { str = value, ['end'] = value, dsc = value, rcp = value }
        bird.orders, bird.item, bird.weather, bird.ability1, bird.ability2 = 1, 0, 0, 0, 0
    end
    return input
end

local function event(result, kind)
    for index, section in ipairs(result.sections) do
        if section.trigger and section.trigger.type == kind then
            return index, section.trigger
        end
    end
end

local function checkRace(result, count, bounds)
    assert(#result.sections == 32 and #result.diagnostics.samples == 32)
    assert(#result.places == count and #result.finishOrder == count)
    assert(result.diagnostics.randomDraws > 0 and result.diagnostics.randomDraws < 1000)
    local maxMask = 2 ^ count - 1
    for lane, place in ipairs(result.places) do
        assert(place >= 0 and place < count and result.finishOrder[place + 1] == lane)
    end
    local priorDistance = math.huge
    local priorLane = 0
    for _, lane in ipairs(result.finishOrder) do
        local distance = result.diagnostics.samples[32][lane].distance
        assert(distance < priorDistance or (distance == priorDistance and lane > priorLane))
        priorDistance, priorLane = distance, lane
    end
    for i, section in ipairs(result.sections) do
        assert(#section.from == count and #section.to == count)
        if section.trigger then
            for _, key in ipairs({ 'user', 'targets', 'param' }) do
                local mask = section.trigger[key] or 0
                assert(mask >= 0 and mask <= maxMask and mask % 1 == 0)
            end
        end
        for lane, sample in ipairs(result.diagnostics.samples[i]) do
            local from = i == 1 and 8 or result.sections[i - 1].to[lane]
            local previous = i == 1 and 0 or result.diagnostics.samples[i - 1][lane].distance
            assert(section.from[lane] == from and section.to[lane] >= 0 and section.to[lane] <= 15)
            assert(section.to[lane] % 1 == 0 and sample.netAdvance == sample.distance - previous)
            -- Diagnostic guardrails for these fixtures, not clamps or retail limits.
            assert(sample.stamina > -10 and sample.stamina < 5)
            assert(sample.netAdvance > -30 and sample.netAdvance < 30)
            if sample.runningAdvance then
                assert(sample.runningAdvance > 0 and sample.runningAdvance < 15)
            end
            if bounds then
                bounds.minStamina = math.min(bounds.minStamina, sample.stamina)
                bounds.maxStamina = math.max(bounds.maxStamina, sample.stamina)
                if sample.runningAdvance then
                    bounds.minAdvance = math.min(bounds.minAdvance, sample.runningAdvance)
                    bounds.maxAdvance = math.max(bounds.maxAdvance, sample.runningAdvance)
                end
            end
        end
    end
end

test('eight generated racers, complete output and input isolation', function()
    local input = sim.synthetic(17, 8)
    local result = sim.run(input)
    checkRace(result, 8)
    assert(equal(input, sim.synthetic(17, 8)))
    assert(result.raceId == input.raceId and result.seed == input.seed and result.weather == input.weather)
end)

test('one through eight lanes terminate and rank uniquely', function()
    for count = 1, 8 do
        checkRace(sim.run(sim.synthetic(13, count)), count)
    end
end)

test('same input reproduces every field; seed alone changes progression', function()
    local input = fixture(8, 130)
    local first = sim.run(input)
    input.seed = 18
    local second = sim.run(input)
    assert(not equal(first.sections, second.sections))
    input.seed = 17
    assert(equal(first, sim.run(input)))
end)

test('Sprint, Keep Pace and Final Spurt spend stamina differently', function()
    local input = fixture(1, 128)
    input.chocobos[1].stats.rcp = 255
    local traces = {}
    for order = 0, 2 do
        input.chocobos[1].orders = order
        traces[order] = sim.run(input).diagnostics.samples
    end
    assert(traces[0][2][1].stamina < traces[1][2][1].stamina)
    assert(not equal(traces[1], traces[2]))
    assert(traces[0][32][1].easedOff)
end)

test('Gallop, Canter, Auto Regen and duplicate Gallop semantics', function()
    local input = fixture(1, 130)
    local baseline = sim.run(input).diagnostics.samples
    local bird = input.chocobos[1]
    bird.ability1 = 1
    local gallop = sim.run(input).diagnostics.samples
    assert(gallop[2][1].runningAdvance > baseline[2][1].runningAdvance)
    bird.ability2 = 1
    assert(equal(gallop, sim.run(input).diagnostics.samples))
    bird.ability1, bird.ability2 = 2, 0
    local canter = sim.run(input).diagnostics.samples
    assert(canter[2][1].runningAdvance == baseline[2][1].runningAdvance)
    assert(canter[16][1].runningAdvance > baseline[16][1].runningAdvance)
    bird.ability1 = 5
    assert(sim.run(input).diagnostics.samples[2][1].stamina > baseline[2][1].stamina)
end)

test('both apples, both biscuits and Gysahl Bomb activate with modeled effects', function()
    for _, kind in ipairs({ 1, 2, 4, 5, 6 }) do
        local hit = false
        for seed = 1, 20 do
            local input = fixture(2, 130)
            input.seed = seed
            input.chocobos[2].orders = 0
            input.chocobos[2].item = kind
            local result = sim.run(input)
            local index, trigger = event(result, kind)
            if index and trigger.targets ~= 0 then
                local samples = result.diagnostics.samples
                local user, target = samples[index][2], samples[index][1]
                if kind == 1 then
                    assert(user.netAdvance > user.runningAdvance and trigger.targets == 2)
                elseif kind == 2 then
                    assert(user.stamina > samples[index - 1][2].stamina and trigger.targets == 2)
                elseif kind == 5 then
                    assert(samples[index - 1][1].stamina - target.stamina > 0.05 and trigger.targets == 1)
                else
                    assert(target.netAdvance < target.runningAdvance and trigger.targets == 1)
                end
                hit = true
                break
            end
        end
        assert(hit, 'no modeled hit for item ' .. kind)
    end
end)

test('Shadow Apple event has no modeled effect', function()
    local input = fixture(1, 130)
    input.chocobos[1].orders = 0
    local baseline = sim.run(input)
    input.chocobos[1].item = 3
    local shadow = sim.run(input)
    assert(event(shadow, 3))
    -- Planning still consumes an item roll, so compare the event section's net vs running advance.
    local index = event(shadow, 3)
    local sample = shadow.diagnostics.samples[index][1]
    assert(math.abs(sample.netAdvance - sample.runningAdvance) < 1e-12)
    assert(not event(baseline, 3))
end)

test('rain emits a mud event with distance loss; sunshine does not', function()
    local input = fixture(8, 128)
    assert(not event(sim.run(input), 0x21))
    input.weather = 6
    local rain = sim.run(input)
    local index, trigger = event(rain, 0x21)
    assert(index and trigger.targets > 0)
    for lane, sample in ipairs(rain.diagnostics.samples[index]) do
        assert((sample.runningAdvance - sample.netAdvance > 1e-12) ==
            (require('bit').band(trigger.targets, 2 ^ (lane - 1)) ~= 0))
    end
    for _, bird in ipairs(input.chocobos) do
        bird.weather = 2
    end
    local rainLovers = sim.run(input)
    local secondIndex, secondTrigger = event(rainLovers, 0x21)
    local band = require('bit').band
    assert(index == secondIndex and band(trigger.targets, secondTrigger.targets) == secondTrigger.targets)
end)

test('stat boundaries 0 and 255', function()
    checkRace(sim.run(fixture(8, 0)), 8)
    checkRace(sim.run(fixture(8, 255)), 8)
end)

test('invalid seeds, weather, stats, enums, and lane arrays are rejected', function()
    local changes = {
        function(r) r.seed = 0 end, function(r) r.seed = math.huge end,
        function(r) r.seed = 0 / 0 end, function(r) r.raceId = -1 end,
        function(r) r.weather = 2 end, function(r) r.chocobos = {} end,
        function(r) r.chocobos[1] = nil end, function(r) r.chocobos[9] = r.chocobos[1] end,
        function(r) r.chocobos[1].stats.str = 256 end, function(r) r.chocobos[1].stats.dsc = 0.5 end,
        function(r) r.chocobos[1].item = 10 end, function(r) r.chocobos[1].ability1 = 7 end,
        function(r) r.chocobos[1].orders = 3 end, function(r) r.chocobos[1].weather = -1 end,
        function(r) r.chocobos[1].weather = 11 end,
    }
    for i, change in ipairs(changes) do
        local input = fixture(2, 128)
        change(input)
        assert(not pcall(sim.run, input), 'accepted malformed case ' .. i)
    end
end)

test('100 seeded eight-racer races satisfy playback and numeric invariants', function()
    local bounds = { minStamina = math.huge, maxStamina = -math.huge,
        minAdvance = math.huge, maxAdvance = -math.huge }
    local simulationSeconds = 0
    for seed = 1, 100 do
        local input = sim.synthetic(seed, 8)
        local start = os.clock()
        local result = sim.run(input)
        simulationSeconds = simulationSeconds + os.clock() - start
        checkRace(result, 8, bounds)
    end
    print(('BATCH n=100 simulate os.clock=%.3fs; stamina=[%.4f, %.4f]; running advance=[%.4f, %.4f]')
        :format(simulationSeconds, bounds.minStamina, bounds.maxStamina, bounds.minAdvance, bounds.maxAdvance))
end)

print(('PASS %d test groups'):format(passed))
