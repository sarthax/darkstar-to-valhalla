-- Durable MariaDB repository for the racing lifecycle: a port of the qualified
-- tools/chocobo-racing-sim/recurring/persistence/mariadb_repository.py contract.
-- query(sql) returns rows (array of column->string, NULL omitted) and the affected row count; it raises on any
-- error and drops its connection, so a transaction is never continued on another session.
local M = {}
local LEASE_SECONDS = 5
local RECOVERY_LIMIT = 16
local INPUTS = { 'race', 'field', 'fieldSeed', 'simulatorSeed', 'simulatorVersion' }

local function equal(a, b)
    if type(a) ~= 'table' or type(b) ~= 'table' then return a == b end
    for k, v in pairs(a) do
        if not equal(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

local function int(value)
    assert(type(value) == 'number' and value % 1 == 0 and math.abs(value) < 2 ^ 53, 'integer out of range')
    return ('%.0f'):format(value)
end

-- identifiers, states and schedule versions only
local function text(value)
    assert(type(value) == 'string' and #value <= 220 and value:match('^[%w%./:_%-]+$'), 'unsafe text value')
    return "'" .. value .. "'"
end

local function blob(value)
    return "X'" .. value:gsub('.', function(c) return ('%02x'):format(c:byte()) end) .. "'"
end

local function integerIn(value, low, high)
    return type(value) == 'number' and value % 1 == 0 and value >= low and value <= high
end

local function checkPublication(draft)
    local race = draft.race
    assert(integerIn(race.raceNo, -2 ^ 52, 2 ^ 52) and race.key == race.scheduleVersion .. '/' .. int(race.raceNo)
        and race.displayNo == race.raceNo % 0x40000 and race.color == race.raceNo % 4
        and race.bettingOpensAt < race.bettingClosesAt and race.bettingClosesAt < race.startsAt
        and race.startsAt < race.endsAt and race.bettingOpensAt <= draft.postedAt and draft.postedAt < race.endsAt
        and #draft.simulatorVersion == 40 and draft.simulatorVersion:match('^[0-9a-f]+$'),
        'invalid published race metadata')
    assert(integerIn(draft.fieldSeed, 1, 2147483646) and integerIn(draft.simulatorSeed, 1, 2147483646),
        'invalid race seed')
    local field, names, count = draft.field, {}, 0
    assert(field.weather == 1 or field.weather == 6, 'invalid published field')
    for lane, bird in pairs(field.chocobos) do
        assert(integerIn(lane, 1, 8), 'invalid published field')
        assert(type(bird.name) == 'string' and bird.name ~= '' and not names[bird.name], 'invalid published racer names')
        names[bird.name], count = true, count + 1
    end
    assert(count == 8, 'invalid published field')
end

local function checkResult(record, result)
    local field = record.field
    local racers = {}
    for lane = 1, 8 do
        local bird = field.chocobos[lane]
        racers[lane] = { stats = bird.stats, orders = bird.orders, item = bird.item, ability1 = bird.ability1,
            ability2 = bird.ability2, weather = bird.weather }
    end
    local ok = result.seed == record.simulatorSeed and result.weather == field.weather
        and result.raceId == record.race.raceNo % 4294967296 and equal(result.chocobos, racers)
    local seen = {}
    for rank = 1, 8 do
        local lane = result.finishOrder[rank]
        ok = ok and integerIn(lane, 1, 8) and not seen[lane] and result.places[lane] == rank - 1
        if lane then seen[lane] = true end
    end
    local previous = { 8, 8, 8, 8, 8, 8, 8, 8 }
    for index = 1, 32 do
        local section = result.sections[index]
        ok = ok and section ~= nil and equal(section.from, previous)
        if not ok then break end
        for lane = 1, 8 do
            ok = ok and integerIn(section.to[lane], 0, 15)
        end
        previous = section.to
    end
    assert(ok and result.sections[33] == nil, 'simulator output does not match claimed race inputs')
end

-- options: query, codec { encode, decode }, prefix (table name prefix), fault(edge) for qualification
function M.new(options)
    local query = assert(options.query, 'query function required')
    local codec = assert(options.codec, 'codec required')
    local fault = options.fault or function() end
    local prefix = options.prefix or 'circuit_'
    local RACE, CLOCK, CONFIG = prefix .. 'race', prefix .. 'clock', prefix .. 'configuration'
    local repo = {}

    local function transaction(body)
        query('SET TRANSACTION ISOLATION LEVEL READ COMMITTED')
        query('START TRANSACTION')
        local ok, a, b = pcall(body)
        if not ok then
            pcall(query, 'ROLLBACK')
            error(a, 0)
        end
        query('COMMIT') -- an error here is an unknown outcome: the caller re-reads on a later tick
        return a, b
    end

    local function encode(record)
        local signed = codec.encode(record)
        return signed:sub(1, -33), signed:sub(-32)
    end

    -- Creates the key check on an empty store; refuses a different integrity key.
    function repo.init()
        -- same verifier value as the qualified contract: the signer's MAC of 'key-check'
        local check = assert(options.sign, 'sign function required')('key-check')
        transaction(function()
            local rows = query('SELECT key_check FROM ' .. CONFIG .. ' FOR UPDATE')
            if #rows == 0 then
                assert(#query('SELECT 1 AS x FROM ' .. RACE .. ' LIMIT 1') == 0, 'racing rows exist without a key check')
                query('INSERT INTO ' .. CONFIG .. ' (key_check) VALUES (' .. blob(check) .. ')')
            else
                assert(#rows == 1 and rows[1].key_check == check, 'incorrect racing repository integrity key')
            end
        end)
    end

    function repo.load(key)
        local row = query('SELECT `key`, version, number, status, ends, revision, payload, mac, quarantined FROM '
            .. RACE .. ' WHERE `key` = ' .. text(key) .. ' FOR UPDATE')[1]
        if not row then return nil end
        if row.quarantined ~= '0' then return { status = 'quarantined' } end
        local ok, record = pcall(function()
            local value = codec.decode(row.payload .. row.mac)
            local race = value.race
            assert(row.key == key and race.key == key and race.scheduleVersion == row.version
                and int(race.raceNo) == row.number and int(race.endsAt) == row.ends and value.status == row.status
                and int(value.revision) == row.revision and value.recordVersion == 1
                and key == race.scheduleVersion .. '/' .. int(race.raceNo), 'record format, revision, or index mismatch')
            return value
        end)
        if ok then return record end
        query('UPDATE ' .. RACE .. ' SET quarantined = 1 WHERE `key` = ' .. text(key))
        return { status = 'quarantined' }
    end

    local function write(record, create)
        local race = record.race
        if create then
            record.revision = 1
            local payload, mac = encode(record)
            query(('INSERT INTO %s (`key`, version, number, ends, status, revision, payload, mac) VALUES (%s,%s,%s,%s,%s,1,%s,%s)')
                :format(RACE, text(race.key), text(race.scheduleVersion), int(race.raceNo), int(race.endsAt),
                    text(record.status), blob(payload), blob(mac)))
            return
        end
        local row = query('SELECT revision FROM ' .. RACE .. ' WHERE `key` = ' .. text(race.key) .. ' FOR UPDATE')[1]
        assert(row, 'cannot update a missing race')
        record.revision = tonumber(row.revision) + 1
        local payload, mac = encode(record)
        query(('UPDATE %s SET status = %s, revision = %s, payload = %s, mac = %s WHERE `key` = %s')
            :format(RACE, text(record.status), int(record.revision), blob(payload), blob(mac), text(race.key)))
    end

    function repo.publish(draft)
        local key = draft.race.key
        local record, created = transaction(function()
            local existing = repo.load(key)
            if existing then
                if existing.status ~= 'quarantined' then
                    for _, name in ipairs(INPUTS) do
                        assert(equal(existing[name], draft[name]), 'race identity already has different published inputs')
                    end
                end
                return existing, false
            end
            checkPublication(draft)
            local value = { recordVersion = 1, status = 'posted', postedAt = draft.postedAt }
            for _, name in ipairs(INPUTS) do value[name] = draft[name] end
            write(value, true)
            fault('publish_before_commit')
            return value, true
        end)
        if created then fault('publish_after_commit') end
        return record, created
    end

    function repo.claim(key, simulatorVersion, now, retry)
        local record, token = transaction(function()
            local value = repo.load(key)
            if not value or (value.status ~= 'posted' and value.status ~= 'started') then return nil end
            local race = value.race
            if not (race.startsAt <= now and now < race.endsAt) or now > race.startsAt + 60 then return nil end
            if retry then
                if value.status ~= 'started' or now < value.leaseUntil then return nil end
            elseif value.status ~= 'posted' then
                return nil
            end
            if value.simulatorVersion ~= simulatorVersion then
                value.status, value.reason = 'unavailable', 'simulator_version_mismatch'
                write(value)
                return value, nil
            end
            local claim = query("SELECT REPLACE(UUID(), '-', '') AS token")[1].token
            value.status, value.claim, value.claimedAt, value.leaseUntil = 'started', claim, now, now + LEASE_SECONDS
            value.startedAt = value.startedAt or now
            write(value)
            fault('claim_before_commit')
            return value, claim
        end)
        if token then fault('claim_after_commit') end
        return record, token
    end

    function repo.commit(key, token, result, now)
        local done = transaction(function()
            local value = repo.load(key)
            if not value or value.status ~= 'started' or value.claim ~= token
                or not (value.claimedAt <= now and now < math.min(value.leaseUntil, value.race.endsAt)) then
                return false
            end
            if result == nil then
                value.status, value.reason = 'unavailable', 'simulation_failed'
            else
                checkResult(value, result)
                value.status, value.result, value.resultCommittedAt = 'result_generated', result, now
            end
            write(value)
            fault('result_before_commit')
            return true
        end)
        if done then fault('result_after_commit') end
        return done
    end

    function repo.finish(race, now)
        if now < race.endsAt then return nil end
        local status = transaction(function()
            local value = repo.load(race.key)
            if value and not equal(value.race, race) then
                if value.status == 'quarantined' then return nil end
                error('completion does not match the stored timetable', 0)
            end
            if not value then
                value = { race = race, recordVersion = 1, status = 'missed' }
                write(value, true)
            elseif value.status == 'result_generated' then
                value.status, value.completedAt = 'completed', now
                write(value)
            elseif value.status == 'posted' or value.status == 'started' then
                if value.status == 'started' then
                    value.status, value.reason = 'unavailable', 'execution_window_expired'
                else
                    value.status = 'missed'
                end
                write(value)
            else
                return nil
            end
            fault('completion_before_commit')
            return value.status
        end)
        if status then fault('completion_after_commit') end
        return status
    end

    function repo.due(version, before)
        local rows = query(('SELECT `key` FROM %s WHERE quarantined = 0 AND status IN (\'posted\',\'started\',\'result_generated\')'
            .. ' AND version = %s AND ends <= %s ORDER BY ends, number LIMIT %d'):format(RACE, text(version), int(before), RECOVERY_LIMIT))
        local out = {}
        for _, row in ipairs(rows) do
            local value = repo.load(row.key)
            if value and value.race then out[#out + 1] = value.race end
        end
        return out
    end

    function repo.watermark(version)
        local row = query('SELECT acknowledged FROM ' .. CLOCK .. ' WHERE version = ' .. text(version))[1]
        return row and tonumber(row.acknowledged)
    end

    function repo.observe(version, now)
        return (transaction(function()
            local row = query('SELECT observed, acknowledged FROM ' .. CLOCK .. ' WHERE version = ' .. text(version) .. ' FOR UPDATE')[1]
            if not row then
                query(('INSERT INTO %s (version, observed, acknowledged) VALUES (%s,%s,NULL)'):format(CLOCK, text(version), int(now)))
                return true
            end
            if now < tonumber(row.observed) or (row.acknowledged and now <= tonumber(row.acknowledged)) then
                return false
            end
            query(('UPDATE %s SET observed = %s WHERE version = %s'):format(CLOCK, int(now), text(version)))
            return true
        end))
    end

    function repo.checkpoint(version, now)
        query(('UPDATE %s SET acknowledged = %s WHERE version = %s AND observed = %s')
            :format(CLOCK, int(now), text(version), int(now)))
    end

    return repo
end

return M
