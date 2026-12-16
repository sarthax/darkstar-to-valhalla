-- Adapted from LandSandBoat contributors' schedule.lua and announcements.lua (GNU GPL).
-- Pin: 0e8e276fd77cb84387d2706c7b8729290aa57edc. See README.md for changes and attribution.
local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local common = dofile(dir .. 'common.lua')
local grade = common.racing.raceGrade
local grades = { grade.C4, grade.C3, grade.C3, grade.C2, grade.C4, grade.C3, grade.C2, grade.C1 }
local wrap = 0x40000
local timeLimit = 2^40
local offsets = { 'registrationOpen', 'registrationClose', 'bettingClose', 'bettingCloseNotice', 'start', 'finish' }
local defaults =
{
    period = 900,
    epochOffset = 1848287, -- In slots, not seconds.
    registrationOpen = 23,
    registrationClose = 29,
    bettingClose = 47, -- Also the publication/betting-open offset for slot +2.
    bettingCloseNotice = 53,
    start = 359,
    finish = 555,
}

local schedule = {}

function schedule.new(overrides)
    assert(overrides == nil or type(overrides) == 'table', 'schedule configuration must be a table')
    local config = common.copy(defaults)
    for key, value in pairs(overrides or {}) do
        assert(defaults[key] ~= nil, 'unknown schedule setting: ' .. tostring(key))
        config[key] = value
    end
    local period = common.integer(config.period, #offsets, 2147483647, 'period')
    local epochOffset = common.integer(config.epochOffset, -2147483648, 2147483647, 'epochOffset')
    local previous = -1
    for _, key in ipairs(offsets) do
        previous = common.integer(config[key], previous + 1, period - 1, key)
    end

    local version = ('circuit-v1:%d:%d:%d:%d:%d:%d:%d:%d'):format(period, epochOffset, config.registrationOpen,
        config.registrationClose, config.bettingClose, config.bettingCloseNotice, config.start, config.finish)
    local instance = {}

    function instance.raceNoAt(timestamp)
        common.integer(timestamp, -timeLimit, timeLimit, 'timestamp')
        return math.floor(timestamp / period) - epochOffset
    end

    local function slotStart(raceNo)
        common.integer(raceNo, -2^42, 2^42, 'race number')
        local slot = raceNo + epochOffset
        -- Leave room for the timetable's look-ahead and look-behind around clock limits.
        common.integer(slot, math.floor(-timeLimit / period) - 4, math.floor(timeLimit / period) + 4, 'slot')
        return slot * period
    end

    function instance.race(raceNo)
        local start = slotStart(raceNo)
        local displayNo = raceNo % wrap
        local raceGrade = grades[raceNo % #grades + 1]
        return {
            key = version .. '/' .. ('%.0f'):format(raceNo),
            scheduleVersion = version,
            raceNo = raceNo,
            displayNo = displayNo,
            displayId = raceGrade * wrap + displayNo,
            grade = raceGrade,
            color = raceNo % 4,
            slotStartsAt = start,
            registrationOpensAt = start - 3 * period + config.registrationOpen,
            registrationClosesAt = start - 2 * period + config.registrationClose,
            bettingOpensAt = start - 2 * period + config.bettingClose,
            bettingClosesAt = start + config.bettingClose,
            startsAt = start + config.start,
            endsAt = start + config.finish,
        }
    end

    function instance.eventsInSlot(raceNo)
        local start = slotStart(raceNo)
        return {
            { kind = 'registration_opened', raceNo = raceNo + 3, at = start + config.registrationOpen },
            { kind = 'registration_closed', raceNo = raceNo + 2, at = start + config.registrationClose },
            { kind = 'betting_closed', raceNo = raceNo, at = start + config.bettingClose },
            { kind = 'field_posted', raceNo = raceNo + 2, at = start + config.bettingClose },
            { kind = 'betting_opened', raceNo = raceNo + 2, at = start + config.bettingClose },
            { kind = 'betting_closing_notice', raceNo = raceNo, at = start + config.bettingCloseNotice },
            { kind = 'race_started', raceNo = raceNo, at = start + config.start },
            { kind = 'race_completed', raceNo = raceNo, at = start + config.finish },
        }
    end

    return instance
end

return schedule
