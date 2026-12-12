local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local field = dofile(dir .. 'field.lua')
local schedule = dofile(dir .. 'schedule.lua')
local lifecycle = dofile(dir .. 'lifecycle.lua')
local simulator = dofile(dir .. '../sim.lua')
local default = schedule.new()
local passed = 0

local function test(name, run)
    local ok, failure = xpcall(run, debug.traceback)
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

local function find(events, kind, raceNo)
    for index, event in ipairs(events) do
        if event.kind == kind and event.raceNo == raceNo then
            return event, index
        end
    end
end

local function rig(calendar, roots, run)
    local now
    local context = { repository = lifecycle.memoryRepository(), simulations = 0 }
    roots = roots or { 7531, 23197 }
    context.engine = lifecycle.new({
        schedule = calendar,
        clock = function() return now end,
        repository = context.repository,
        fieldSeed = roots[1],
        simulatorSeed = roots[2],
        simulate = function(input)
            context.simulations = context.simulations + 1
            return (run or simulator.run)(input)
        end,
    })
    function context.tickAt(timestamp)
        now = timestamp
        return context.engine.tick()
    end
    return context
end

local namesEnv = {}
setfenv(assert(loadfile(dir .. '../../../scripts/globals/chocobo_raising_names.lua')), namesEnv)()
local eligible = {}
for id = 12, 830 do
    local name = namesEnv.CHOCOBO_NAMES[id]
    if name then
        eligible[name] = true
    end
end
local stars = { ShilverChariot = 1, MegaFlare = 1, LunarHarvester = 2 }

local function checkField(snapshot)
    assert(snapshot.weather == 1 or snapshot.weather == 6)
    assert(#snapshot.chocobos == 8)
    local seen = {}
    local function range(value, minimum, maximum)
        assert(value % 1 == 0 and value >= minimum and value <= maximum)
    end
    for lane, bird in ipairs(snapshot.chocobos) do
        assert((eligible[bird.name] or stars[bird.name] == lane) and not seen[bird.name])
        seen[bird.name] = true
        range(bird.orders, 0, 2)
        range(bird.item, 1, 6)
        range(bird.ability1, 0, 6)
        range(bird.ability2, 0, 6)
        range(bird.weather, 0, 6)
        range(bird.color, 0, 4)
        range(bird.gender, 0, 1)
        range(bird.size, 1, 2)
        range(bird.temperament, 0, 4)
        for _, stat in ipairs({ 'str', 'end', 'dsc', 'rcp' }) do
            range(bird.stats[stat], 0, 255)
        end
        assert(bird.ability1 ~= 0 or bird.ability2 == 0)
        assert(bird.ability1 ~= bird.ability2 or bird.ability1 <= 1)
    end
end

local function checkResult(result, snapshot)
    assert(result.weather == snapshot.weather and #result.sections == 32)
    assert(#result.finishOrder == 8 and #result.places == 8 and #result.chocobos == 8)
    local seen = {}
    for rank, lane in ipairs(result.finishOrder) do
        assert(lane >= 1 and lane <= 8 and not seen[lane] and result.places[lane] == rank - 1)
        seen[lane] = true
    end
    for lane, bird in ipairs(result.chocobos) do
        local posted = snapshot.chocobos[lane]
        for key, value in pairs(bird) do
            assert(equal(value, posted[key]))
        end
    end
    for index, section in ipairs(result.sections) do
        assert(#section.from == 8 and #section.to == 8)
        for lane, position in ipairs(section.to) do
            assert(position % 1 == 0 and position >= 0 and position <= 15)
            assert(section.from[lane] == (index == 1 and 8 or result.sections[index - 1].to[lane]))
        end
    end
end

test('deterministic field and seed sensitivity', function()
    local first = field.generate(12346, 77119)
    field.generate(29, 5)
    assert(equal(first, field.generate(12346, 77119)))
    assert(not equal(first, field.generate(12346, 99119)))
    assert(not pcall(field.generate, 12346, 0))
    assert(not pcall(field.generate, 0.5, 1))
end)

test('eight unique eligible names and valid stats, abilities and appearances', function()
    local duplicateGallop = false
    local weather = {}
    local strategies = {}
    for i = 1, 512 do
        local snapshot = field.generate(i, i * 104729)
        checkField(snapshot)
        weather[snapshot.weather] = true
        for _, bird in ipairs(snapshot.chocobos) do
            strategies[bird.orders .. '/' .. bird.item] = true
            duplicateGallop = duplicateGallop or bird.ability1 == 1 and bird.ability2 == 1
        end
    end
    for _, combination in ipairs({ '0/3', '1/1', '1/2', '1/4', '1/5', '2/1', '2/6' }) do
        assert(strategies[combination])
    end
    assert(duplicateGallop and weather[1] and weather[6])
end)

test('all eight templates and only upstream stat scaling bands', function()
    local templates = {
        { 0, 3, 255, 255, 0, 0 }, { 1, 1, 128, 192, 160, 160 },
        { 1, 2, 192, 128, 192, 128 }, { 1, 4, 224, 192, 96, 128 },
        { 1, 5, 128, 96, 224, 192 }, { 2, 1, 255, 255, 128, 0 },
        { 2, 6, 192, 0, 192, 255 }, { 2, 6, 255, 255, 64, 64 },
    }
    local allowed, originals = {}, {}
    local function key(values)
        return table.concat(values, '/')
    end
    for _, template in ipairs(templates) do
        originals[key(template)] = false
        for _, band in ipairs({ { 645, 830 }, { 990, 1030 } }) do
            for scale = band[1], band[2] do
                local scaled = { template[1], template[2] }
                for i = 3, 6 do
                    scaled[i] = math.min(math.floor(template[i] * scale / 1000), 255)
                end
                allowed[key(scaled)] = true
            end
        end
    end
    local large, boosted = false, false
    for i = 1, 512 do
        -- Slot 0 has no eligible stars, so every lane must be template-based.
        for _, bird in ipairs(field.generate(0, i * 104729).chocobos) do
            local stats = bird.stats
            local signature = key({ bird.orders, bird.item, stats.str, stats['end'], stats.dsc, stats.rcp })
            assert(allowed[signature])
            if originals[signature] ~= nil then
                originals[signature] = true
            end
            if bird.orders == 0 then
                large = large or stats.str < 220
            elseif bird.orders == 1 and bird.item == 1 then
                boosted = boosted or stats.str > 128
            end
        end
    end
    for _, seen in pairs(originals) do
        assert(seen)
    end
    assert(large and boosted)
end)

test('recurring star eligibility, optional joins and copied star stats', function()
    local firstStar
    local roster = {
        [2] = { 'ShilverChariot' },
        [3] = { 'MegaFlare', 'LunarHarvester' },
        [6] = { 'ShilverChariot' },
        [7] = { 'MegaFlare', 'LunarHarvester' },
    }
    for slot = 0, 7 do
        local joins = { 0, 0 }
        for i = 1, 64 do
            local seed = i * 104729
            local snapshot = field.generate(56 + slot, seed)
            for lane, bird in ipairs(snapshot.chocobos) do
                if stars[bird.name] then
                    assert(roster[slot] and roster[slot][lane] == bird.name)
                    joins[lane] = joins[lane] + 1
                    if bird.name == 'ShilverChariot' and not firstStar then
                        firstStar = field.generate(slot + 8, seed).chocobos[lane]
                        assert(firstStar.name == bird.name and firstStar.stats.str == 191)
                        bird.stats.str = -1
                        assert(firstStar.stats.str == 191)
                        assert(field.generate(slot + 16, seed).chocobos[lane].stats.str == 191)
                    end
                end
            end
        end
        for lane in ipairs(roster[slot] or {}) do
            assert(joins[lane] > 0 and joins[lane] < 64)
        end
    end
    assert(firstStar)
end)

test('exact slot and event boundaries with upstream race offsets', function()
    local slot = 1848287 * 900
    assert(default.raceNoAt(slot - 1) == -1 and default.raceNoAt(slot) == 0)
    assert(default.raceNoAt(slot + 899) == 0 and default.raceNoAt(slot + 900) == 1)
    local race = default.race(0)
    assert(race.slotStartsAt == slot and race.startsAt == slot + 359 and race.endsAt == slot + 555)
    assert(race.registrationOpensAt == slot - 2700 + 23 and race.registrationClosesAt == slot - 1800 + 29)
    assert(race.bettingOpensAt == slot - 1800 + 47 and race.bettingClosesAt == slot + 47)
    local expected = {
        { 'registration_opened', 3, 23 }, { 'registration_closed', 2, 29 },
        { 'betting_closed', 0, 47 }, { 'field_posted', 2, 47 }, { 'betting_opened', 2, 47 },
        { 'betting_closing_notice', 0, 53 }, { 'race_started', 0, 359 }, { 'race_completed', 0, 555 },
    }
    local events = default.eventsInSlot(0)
    assert(#events == #expected)
    for i, event in ipairs(events) do
        assert(equal(event, { kind = expected[i][1], raceNo = expected[i][2], at = slot + expected[i][3] }))
    end
end)

test('eight-race grade cycle, four colors and wrapped display identity', function()
    local grades = { 15, 14, 14, 13, 15, 14, 13, 12 }
    for raceNo = -8, 15 do
        local race = default.race(raceNo)
        assert(race.raceNo == raceNo and race.grade == grades[raceNo % 8 + 1] and race.color == raceNo % 4)
        assert(race.displayId == race.grade * 0x40000 + race.displayNo)
    end
    assert(default.race(-1).displayNo == 0x3ffff)
    assert(default.race(0x3ffff).displayNo == 0x3ffff)
    assert(default.race(0x40000).displayNo == 0 and default.race(0x40001).displayNo == 1)
end)

local shortConfig = {
    period = 12, epochOffset = -13, registrationOpen = 0, registrationClose = 1,
    bettingClose = 2, bettingCloseNotice = 3, start = 5, finish = 8,
}

test('internal identity survives display and adapter correlation reuse', function()
    local calendar = schedule.new(shortConfig)
    local context = rig(calendar)
    local keys = {}
    for _, raceNo in ipairs({ 0, 0x40000, 0x100000000 }) do
        local race = calendar.race(raceNo)
        assert(race.displayId == calendar.race(0).displayId and not keys[race.key])
        assert(race.key ~= default.race(0).key)
        context.tickAt(race.startsAt)
        context.tickAt(race.endsAt)
        keys[race.key] = true
        assert(context.engine.getRace(raceNo).race.raceNo == raceNo)
        assert(context.engine.getResult(raceNo).raceId == raceNo % 0x100000000)
    end
    assert(context.simulations == 3 and context.engine.getResult(0).raceId == 0)
end)

test('schedule validation and explicit period customization', function()
    for _, invalid in ipairs({
        false, 1, { something = 9 }, { period = 555 }, { period = 900.5 }, { period = math.huge },
        { epochOffset = 0.1 }, { registrationOpen = -1 }, { registrationClose = 23 },
        { bettingClose = 29 }, { bettingCloseNotice = 359 }, { start = 555 }, { finish = 900 },
    }) do
        assert(not pcall(schedule.new, invalid))
    end
    local long = schedule.new({ period = 1800 })
    assert(long.race(0).startsAt - long.race(0).slotStartsAt == 359)
    assert(long.race(0).endsAt - long.race(0).slotStartsAt == 555)
    local input = { period = 600 }
    local custom = schedule.new(input)
    input.period = 500
    assert(custom.race(1).slotStartsAt - custom.race(0).slotStartsAt == 600)
    assert(equal(schedule.new({ period = 900 }).race(0), default.race(0)))
    local short = schedule.new(shortConfig)
    local race = short.race(13)
    assert(race.slotStartsAt == 0 and short.raceNoAt(-1) == 12 and short.raceNoAt(0) == 13)
    assert(race.bettingOpensAt == -22 and race.startsAt == 5 and race.endsAt == 8)
    assert(not pcall(short.raceNoAt, 1.5) and not pcall(short.raceNoAt, 2^41))
end)

test('stable published snapshot and correct notification order', function()
    local race = default.race(20)
    local context = rig(default)
    local engine = context.engine
    context.tickAt(race.bettingOpensAt - 1)
    assert(engine.getRace(20).status == 'unposted' and not context.repository.load(race.key))
    local events = context.tickAt(race.bettingOpensAt)
    local published, postedIndex = find(events, 'field_posted', 20)
    local opened, openedIndex = find(events, 'betting_opened', 20)
    assert(published and opened and postedIndex < openedIndex and not published.recovered)
    local record = context.repository.load(race.key)
    local public = engine.getRace(20)
    assert(public.status == 'posted' and equal(public.field, record.field))
    assert(public.simulatorSeed == nil and public.fieldSeed == nil and public.result == nil)
    public.field.chocobos[1].stats.str = -1
    public.race.raceNo = -1
    context.tickAt(race.bettingOpensAt + 1)
    local closed = context.tickAt(race.bettingClosesAt)
    local notice = context.tickAt(race.bettingClosesAt + 6)
    assert(find(closed, 'betting_closed', 20) and not find(closed, 'betting_closing_notice', 20))
    assert(find(notice, 'betting_closing_notice', 20))
    assert(equal(record, context.repository.load(race.key)))
    assert(equal(engine.getRace(20).field, record.field) and context.simulations == 0)
end)

test('strict start gate, qualified input and withheld immutable result', function()
    local race = default.race(28)
    local context
    context = rig(default, nil, function(input)
        assert(context.engine.getRace(28).status == 'started' and not context.engine.getResult(28))
        return simulator.run(input)
    end)
    local engine = context.engine
    context.tickAt(race.bettingOpensAt)
    local posted = engine.getRace(28).field
    context.tickAt(race.startsAt - 1)
    assert(context.simulations == 0 and not engine.getResult(28))
    local events = context.tickAt(race.startsAt)
    local started, startIndex = find(events, 'race_started', 28)
    local generated, resultIndex = find(events, 'result_generated', 28)
    assert(started and generated and not generated.result and startIndex < resultIndex)
    assert(engine.getRace(28).status == 'result_generated' and not engine.getResult(28))
    local private = context.repository.load(race.key)
    checkResult(private.result, posted)
    assert(private.result.seed == private.simulatorSeed and private.fieldSeed ~= private.simulatorSeed)
    assert(equal(posted, engine.getRace(28).field))
    context.tickAt(race.endsAt - 1)
    assert(not engine.getResult(28))
    assert(find(context.tickAt(race.endsAt), 'race_completed', 28))
    assert(engine.getRace(28).status == 'completed' and engine.getRace(28).completedAt == race.endsAt)
    local result = engine.getResult(28)
    assert(equal(result, private.result))
    result.finishOrder[1] = 0
    assert(equal(engine.getResult(28), private.result) and context.simulations == 1)
end)

test('independent engine, field and simulation streams', function()
    local raceNo = 32
    local race = default.race(raceNo)
    local a = rig(default, { 7531, 23197 })
    local b = rig(default, { 7531, 11 })
    local c = rig(default, { 7, 23197 })
    a.tickAt(race.startsAt)
    assert(b.engine.getRace(raceNo).status == 'unposted')
    b.tickAt(race.startsAt)
    c.tickAt(race.startsAt)
    local storedA, storedB, storedC = a.repository.load(race.key), b.repository.load(race.key), c.repository.load(race.key)
    assert(equal(storedA.field, storedB.field) and storedA.simulatorSeed ~= storedB.simulatorSeed)
    assert(not equal(storedA.field, storedC.field) and storedA.simulatorSeed == storedC.simulatorSeed)
    a.tickAt(race.endsAt)
    assert(a.engine.getResult(raceNo) and not b.engine.getResult(raceNo) and not c.engine.getResult(raceNo))
end)

test('repeated and regressed ticks never replay or expose a result early', function()
    local race = default.race(33)
    local context = rig(default)
    context.tickAt(race.startsAt - 1)
    assert(find(context.tickAt(race.startsAt), 'race_started', 33))
    assert(#context.tickAt(race.startsAt) == 0 and #context.tickAt(race.startsAt - 10) == 0)
    assert(#context.tickAt(race.startsAt) == 0 and not context.engine.getResult(33))
    assert(find(context.tickAt(race.endsAt), 'race_completed', 33))
    assert(#context.tickAt(race.startsAt) == 0 and #context.tickAt(race.endsAt) == 0)
    assert(context.engine.getResult(33) and context.simulations == 1)
end)

test('lookback inclusive at 60 seconds, dropped after 61 and skipped races bounded', function()
    local race = default.race(35)
    local caught = rig(default)
    caught.tickAt(race.startsAt - 1)
    local starts = find(caught.tickAt(race.startsAt + 60), 'race_started', 35)
    assert(starts and starts.at == race.startsAt and starts.observedAt == race.startsAt + 60)
    assert(caught.simulations == 1 and not caught.engine.getResult(35))
    local late = rig(default)
    late.tickAt(race.bettingOpensAt)
    late.tickAt(race.startsAt - 1)
    assert(not find(late.tickAt(race.startsAt + 61), 'race_started', 35))
    local later = default.race(1000035)
    local events = late.tickAt(later.startsAt)
    assert(find(events, 'race_missed', 35) and find(events, 'race_started', later.raceNo))
    assert(#events <= 12 and late.simulations == 1)
    assert(late.engine.getRace(35).status == 'missed' and not late.engine.getResult(35))
    assert(late.engine.getRace(54321).status == 'missed' and not late.repository.load(default.race(54321).key))
    assert(#late.tickAt(race.startsAt) == 0 and late.simulations == 1)
end)

test('late completion recovery and first-tick bootstrap without backdating starts', function()
    local race = default.race(50)
    local context = rig(default)
    local events = context.tickAt(race.startsAt)
    assert(find(events, 'field_posted', 50).recovered and context.simulations == 1)
    local time = race.endsAt + 900
    local completion = find(context.tickAt(time), 'race_completed', 50)
    assert(completion and completion.at == race.endsAt and completion.observedAt == time)
    assert(context.engine.getResult(50) and context.simulations == 1)

    local cold = rig(default)
    local bootstrap = cold.tickAt(race.startsAt + 1)
    assert(cold.simulations == 0 and #bootstrap == 2)
    assert(find(bootstrap, 'field_posted', 51).recovered and find(bootstrap, 'field_posted', 52).recovered)
    assert(not find(bootstrap, 'betting_opened', 51) and not cold.engine.getResult(50))
    assert(find(cold.tickAt(race.endsAt), 'race_missed', 50))
end)

test('missed publication is recovered only for still-open betting windows', function()
    local race = default.race(70)
    local context = rig(default)
    context.tickAt(race.bettingOpensAt - 1)
    local recoveredAt = race.bettingOpensAt + 61
    local events = context.tickAt(recoveredAt)
    local published = find(events, 'field_posted', 70)
    assert(published and published.recovered and published.at == recoveredAt)
    assert(not find(events, 'betting_opened', 70))
    assert(context.engine.getRace(70).postedAt == recoveredAt)

    local late = rig(default)
    late.tickAt(race.bettingOpensAt - 1)
    late.tickAt(race.bettingClosesAt)
    assert(late.engine.getRace(70).status == 'unposted' and late.simulations == 0)
    assert(find(late.tickAt(race.startsAt), 'field_posted', 70).recovered)
    assert(late.simulations == 1)
end)

test('custom short slots never simulate an expired start in the replay window', function()
    local short = schedule.new(shortConfig)
    local race = short.race(13)
    local context = rig(short)
    context.tickAt(race.startsAt - 1)
    local events = context.tickAt(race.endsAt)
    assert(find(events, 'race_missed', 13) and not find(events, 'race_started', 13))
    assert(context.simulations == 0)
    local current = short.race(17)
    events = context.tickAt(current.startsAt)
    assert(not find(events, 'betting_opened', 15) and not find(events, 'race_started', 16))
    assert(find(events, 'race_started', 17) and context.simulations == 1)
end)

test('failed simulator attempt is terminal and never publishes a result', function()
    local race = default.race(54)
    local context = rig(default, nil, function() error('injected failure') end)
    assert(find(context.tickAt(race.startsAt), 'simulation_failed', 54))
    context.tickAt(race.endsAt)
    context.tickAt(race.startsAt)
    assert(context.simulations == 1 and context.engine.getRace(54).status == 'failed')
    assert(not context.engine.getResult(54))
end)

test('24-hour accelerated default campaign', function()
    local startCPU = os.clock()
    local context = rig(default)
    local start = default.race(0).slotStartsAt
    local counts = {}
    local published = {}
    local completed = {}
    local digest = 0
    local transitions = 0
    for now = start, start + 24 * 60 * 60 - 1 do
        for _, event in ipairs(context.tickAt(now)) do
            local kind, raceNo = event.kind, event.raceNo
            local race = default.race(raceNo)
            assert(race.key == event.key and event.at == now and event.observedAt == now)
            counts[kind] = (counts[kind] or 0) + 1
            transitions = transitions + 1
            if kind == 'field_posted' then
                assert(not published[event.key] and now < race.bettingClosesAt)
                local snapshot = context.engine.getRace(raceNo).field
                checkField(snapshot)
                published[event.key] = snapshot
            elseif kind == 'betting_opened' then
                assert(published[event.key] and now == race.bettingOpensAt)
            elseif kind == 'race_started' or kind == 'result_generated' then
                assert(published[event.key] and now == race.startsAt and not context.engine.getResult(raceNo))
            elseif kind == 'race_completed' then
                assert(not completed[event.key] and now == race.endsAt)
                completed[event.key] = true
                local result = assert(context.engine.getResult(raceNo))
                checkResult(result, published[event.key])
                for _, lane in ipairs(result.finishOrder) do
                    digest = (digest * 31 + lane) % 2147483647
                end
                for _, section in ipairs(result.sections) do
                    for _, position in ipairs(section.to) do
                        digest = (digest * 31 + position) % 2147483647
                    end
                end
            end
        end
    end
    local expected = {
        registration_opened = 96, registration_closed = 96, field_posted = 98,
        betting_opened = 96, betting_closed = 96, betting_closing_notice = 96,
        race_started = 96, result_generated = 96, race_completed = 96,
    }
    assert(equal(counts, expected) and context.simulations == 96 and transitions == 866)
    for raceNo = 0, 95 do
        local record = context.engine.getRace(raceNo)
        assert(record.status == 'completed' and equal(record.field, published[record.race.key]))
    end
    for raceNo = 96, 97 do
        assert(context.engine.getRace(raceNo).status == 'posted' and not context.engine.getResult(raceNo))
    end
    print(('CAMPAIGN slots=96 ticks=86400 completed=%d simulations=%d events=%d invariant_violations=0 digest=%d cpu_seconds=%.3f')
        :format(counts.race_completed, context.simulations, transitions, digest, os.clock() - startCPU))
    print('CAMPAIGN registration_opened=96 registration_closed=96 field_posted=98 betting_opened=96 betting_closed=96 ' ..
        'betting_closing_notice=96 race_started=96 result_generated=96 race_completed=96')
end)

print(('PASS %d recurring racing test groups'):format(passed))
