-- Adapts post/run from LandSandBoat contributors' race.lua (GNU GPL), with DSP offline recovery.
-- Pin: 0e8e276fd77cb84387d2706c7b8729290aa57edc. See README.md for changes and attribution.
local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local common = dofile(dir .. 'common.lua')
local field = dofile(dir .. 'field.lua')
local simulator = dofile(dir .. '../sim.lua')
local simulatorVersion = '97037d1edcf4c4c2474442ed843bcdafa8bae83c'
local lifecycle = {}

function lifecycle.memoryRepository()
    local records = {}
    return {
        load = function(key)
            return common.copy(records[key])
        end,
        save = function(record)
            records[record.race.key] = common.copy(record)
        end,
    }
end

local function raceSeed(root, raceNo)
    -- Permute adjacent race numbers before seeding, rather than feeding nearly
    -- identical seeds to the first field draw. All intermediates are exact in LuaJIT.
    return (root - 1 + (raceNo % common.seedMax) * 104729) % common.seedMax + 1
end

function lifecycle.new(options)
    local schedule = assert(options.schedule, 'schedule is required')
    local clock = options.clock
    assert(type(clock) == 'function', 'clock is required')
    local repository = options.repository or lifecycle.memoryRepository()
    local simulate = options.simulate or simulator.run
    local fieldRoot = common.integer(options.fieldSeed, 1, common.seedMax, 'field seed')
    local simRoot = common.integer(options.simulatorSeed, 1, common.seedMax, 'simulator seed')
    assert(fieldRoot ~= simRoot, 'field and simulator seed roots must differ')

    local active = {}
    local highWater
    local ticking = false
    local engine = {}

    local function publish(race, now)
        local record = repository.load(race.key)
        if record then
            return record, false
        end

        local fieldSeed = raceSeed(fieldRoot, race.raceNo)
        record = {
            race = race,
            status = 'posted',
            postedAt = now,
            field = field.generate(race.raceNo, fieldSeed),
            fieldSeed = fieldSeed,
            simulatorSeed = raceSeed(simRoot, race.raceNo),
            simulatorVersion = simulatorVersion,
        }
        repository.save(record)
        active[race.raceNo] = race
        return record, true
    end

    local function poll()
        local now = clock()
        local current = schedule.raceNoAt(now)
        local events = {}
        if highWater and now <= highWater then
            return events
        end

        local function emit(kind, race, at, recovered)
            events[#events + 1] = {
                kind = kind,
                raceNo = race.raceNo,
                key = race.key,
                at = at,
                observedAt = now,
                recovered = recovered or nil,
            }
        end

        local function post(race, at, recovered)
            local record, created = publish(race, now)
            if created then
                emit('field_posted', race, at, recovered)
            end
            return record
        end

        local function start(race, at)
            if now >= race.endsAt then
                return
            end
            local record = post(race, at, true)
            if record.status ~= 'posted' then
                return
            end

            record.status = 'started'
            record.startedAt = now
            repository.save(record)
            emit('race_started', race, at)

            local ok, result = pcall(simulate, {
                raceId = race.raceNo % 0x100000000,
                seed = record.simulatorSeed,
                weather = record.field.weather,
                chocobos = common.copy(record.field.chocobos),
            })
            if ok and type(result) == 'table' then
                record.status = 'result_generated'
                record.result = result
                repository.save(record)
                emit('result_generated', race, at)
            else
                record.status = 'failed'
                record.failure = ok and 'simulator returned no result' or tostring(result)
                repository.save(record)
                active[race.raceNo] = nil
                emit('simulation_failed', race, at)
            end
        end

        local function finish(race)
            local record = repository.load(race.key) or { race = race }
            if record.status == 'result_generated' then
                record.status = 'completed'
                record.completedAt = now
                repository.save(record)
                emit('race_completed', race, race.endsAt)
            elseif not record.status or record.status == 'posted' then
                record.status = 'missed'
                repository.save(record)
                emit('race_missed', race, race.endsAt)
            end
            active[race.raceNo] = nil
        end

        local from = highWater and math.max(highWater + 1, now - 60) or now
        -- Finalize already-tracked races even if their end edge fell outside the
        -- replay window. Never look up historical slots to run their simulations.
        local expired = {}
        for raceNo, race in pairs(active) do
            if race.endsAt < from then
                expired[#expired + 1] = raceNo
            end
        end
        table.sort(expired)
        for _, raceNo in ipairs(expired) do
            finish(active[raceNo])
        end

        for slot = schedule.raceNoAt(from), current do
            for _, event in ipairs(schedule.eventsInSlot(slot)) do
                if event.at >= from and event.at <= now then
                    local race = schedule.race(event.raceNo)
                    local kind = event.kind
                    if kind == 'field_posted' then
                        if now < race.bettingClosesAt then
                            post(race, event.at)
                        end
                    elseif kind == 'betting_opened' then
                        if now < race.bettingClosesAt then
                            emit(kind, race, event.at)
                        end
                    elseif kind == 'race_started' then
                        start(race, event.at)
                    elseif kind == 'race_completed' then
                        finish(race)
                    else
                        emit(kind, race, event.at)
                    end
                end
            end
        end

        -- Bootstrap or restore only the currently open fields. Publication here
        -- does not fabricate a betting-open event for a missed timetable edge.
        for raceNo = current, current + 2 do
            local race = schedule.race(raceNo)
            if now >= race.bettingOpensAt and now < race.bettingClosesAt then
                post(race, now, true)
            end
        end
        highWater = now
        return events
    end

    function engine.tick()
        assert(not ticking, 'lifecycle tick is not reentrant')
        ticking = true
        local ok, events = pcall(poll)
        ticking = false
        if not ok then
            error(events, 0)
        end
        return events
    end

    function engine.getRace(raceNo)
        local race = schedule.race(raceNo)
        local record = repository.load(race.key)
        if not record then
            return {
                race = race,
                status = highWater and highWater >= race.endsAt and 'missed' or 'unposted',
            }
        end

        return {
            race = record.race,
            status = record.status,
            field = record.field,
            postedAt = record.postedAt,
            startedAt = record.startedAt,
            completedAt = record.completedAt,
        }
    end

    function engine.getResult(raceNo)
        local record = repository.load(schedule.race(raceNo).key)
        if record and record.status == 'completed' then
            return record.result
        end
    end

    return engine
end

return lifecycle
