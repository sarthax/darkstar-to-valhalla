-- What players can see of the recurring races: tote boards, entrant packets, announcements and queries.
-- Adapted from LandSandBoat scripts/globals/hobbies/chocobo_racing/{toteboard,announcements}.lua (GNU GPL, commit 5f77448970).
-- Read only. Results are only ever shown for completed races. No bets exist, so every pair shows "no bet".
--
-- Client ids were checked against the installed client's zone 70 files (dialog ROM4/1/15.DAT, events ROM4/0/75.DAT):
-- every text id is LandSandBoat's minus 33; events 333-337 are on the five tote board npcs.
local bit = require('bit')

local M = {}

local VANADIEL_EPOCH = 1009810800
local NO_BET = 50000
local TEXT = {
    PROCEED_TO_GRANDSTAND = 9183,
    RACE_STARTING         = 9292,
    RACE_STARTING_END     = 9293,
    RACE_NAME_OFFSET      = 9482, -- + 2 * grade
}
local NPC = {
    TIMEKEEPER = 17064033,
    MASTER1    = 17064034, -- Master1..4, one per attendant color
}
M.TEXT, M.NPC, M.NO_BET = TEXT, NPC, NO_BET

local function byte(value)
    return string.char(math.floor(value) % 256)
end

local function u16(value)
    return byte(value) .. byte(value / 256)
end

local function u32(value)
    return u16(value % 65536) .. u16(math.floor(value / 65536))
end

local function zeros(count)
    return string.rep('\0', count)
end

local function statWord(stats)
    return stats.str + stats['end'] * 256 + stats.dsc * 65536 + stats.rcp * 16777216
end

local function dnaWord(bird)
    return bit.bor(bit.lshift(bird.ability1, 9), bit.lshift(bird.ability2, 13), bit.lshift(bird.temperament, 17),
        bit.lshift(bird.weather, 20), bit.lshift(bird.gender, 24), bit.lshift(bird.color, 25), bit.lshift(bird.size, 28)) % 4294967296
end

-- 0x074 modes 1 to 4, each the 176 bytes that follow the packet header
function M.listPayloads(param, weather, chocobos)
    local function mode(number, size, data)
        return u32(param) .. zeros(8) .. u16(number) .. u16(size) .. data .. zeros(160 - #data)
    end
    local out = { mode(1, 8, u32(weather * 32 + 8) .. u32(0xC0000000)) }
    if chocobos then
        local stats, names = {}, {}
        for lane = 1, 8 do
            local bird = chocobos[lane]
            stats[lane] = byte(bird.orders + bird.item * 16) .. zeros(3) .. u32(statWord(bird.stats)) .. u32(dnaWord(bird))
            local name = bird.name:sub(1, 15)
            names[lane] = zeros(4) .. name .. zeros(16 - #name)
        end
        out[#out + 1] = mode(2, 96, table.concat(stats))
        out[#out + 1] = mode(3, 160, table.concat(names))
    end
    out[#out + 1] = mode(4, 0, '')
    return out
end

-- 0x073, the 68 bytes after the header: 28 quinella pairs, all "no bet"
function M.oddsPayload(param, grade, shownNo)
    return u32(param) .. u32(grade * 0x40000 + shownNo % 0x40000) .. zeros(4) .. string.rep(u16(NO_BET), 28)
end

-- schedule: recurring/schedule.lua instance. service: getRace/getResult. clock: unix seconds.
function M.new(schedule, service, clock)
    local api = {}
    local fields, cached = {}, {}

    -- A published field never changes, so keep the last few and leave the database alone.
    local function field(raceNo)
        if fields[raceNo] then return fields[raceNo] end
        local record = service.getRace(raceNo)
        if not record or not record.field then return nil end
        fields[raceNo] = record.field
        cached[#cached + 1] = raceNo
        if #cached > 8 then fields[table.remove(cached, 1)] = nil end
        return record.field
    end
    api.field = field

    local function nextToClose()
        local raceNo = schedule.raceNoAt(clock())
        if clock() >= schedule.race(raceNo).bettingClosesAt then raceNo = raceNo + 1 end
        return raceNo
    end

    -- newest race of an attendant color that has been posted
    local function raceOfColor(color)
        local newest = nextToClose() + 1
        return newest - (newest % 4 - color) % 4
    end

    function api.toteboardTrigger(player, eventId)
        local raceNo = schedule.raceNoAt(clock())
        if clock() >= schedule.race(raceNo).startsAt then raceNo = raceNo + 1 end
        local nextField = field(raceNo)
        M.openBoard(player, eventId, nextField and nextField.weather or 1, 2, clock())
    end

    function api.toteboardUpdate(player, option)
        local raceNo = nextToClose()
        local race = schedule.race(raceNo)
        if option == 3 or option == 4 then
            local closesIn = math.max(race.bettingClosesAt - clock(), 0)
            player:updateEvent(closesIn, clock() - VANADIEL_EPOCH, 0, 0, 0, closesIn, 1, race.color)
            return
        end
        local lane = math.floor(option / 8)
        local current = option % 8 == 0 and lane >= 0 and lane < 8 and field(raceNo)
        if not current then return end
        local bird = current.chocobos[lane + 1]
        player:updateEventString(bird.name, bird.name, bird.name, bird.name)
        player:updateEvent(6, 0, bird.orders, bird.item, statWord(bird.stats), dnaWord(bird), 1, lane * 2)
    end

    -- packet 0x09B: kind 1 asks for odds (answer 0x073), kind 2 for the entrant list (answer 0x074)
    function api.request(param, kind)
        if param < 0 or param > 3 then return nil end
        local race = schedule.race(raceOfColor(param))
        if kind == 1 then
            return 0x73, { M.oddsPayload(param, race.grade, race.displayNo) }
        elseif kind == 2 then
            local current = field(race.raceNo)
            return 0x74, M.listPayloads(param, current and current.weather or 1, current and current.chocobos)
        end
    end

    local function say(players, event)
        local race = schedule.race(event.raceNo)
        local master = GetNPCByID(NPC.MASTER1 + race.color)
        if not master then return end
        local nameId = TEXT.RACE_NAME_OFFSET + 2 * race.grade
        for _, player in pairs(players) do
            if event.kind == 'race_started' then
                player:messageText(master, TEXT.RACE_STARTING, false, 5)
                player:messageSpecialFrom(master, nameId, race.displayNo, nameId, 0, 0, false)
                player:messageText(master, TEXT.RACE_STARTING_END, false, 5)
            else
                player:messageSpecialFrom(master, nameId, race.displayNo, nameId, 0, 0, false)
                player:messageText(master, TEXT.PROCEED_TO_GRANDSTAND, false, 5)
            end
        end
    end

    -- Zone-wide calls for the two edges that do not invite betting or signups, which do not exist yet.
    function api.announce(events)
        for _, event in ipairs(events) do
            if (event.kind == 'race_started' or event.kind == 'betting_closing_notice')
                and not event.recovered and event.observedAt - event.at <= 5 then
                local anchor = GetNPCByID(NPC.TIMEKEEPER)
                if anchor then say(anchor:getZone():getPlayers(), event) end
            end
        end
    end

    -- Plain-text summaries for the player command.
    function api.upcoming()
        local now, lines = clock(), {}
        local first = schedule.raceNoAt(now)
        if now >= schedule.race(first).endsAt then first = first + 1 end
        for raceNo = first, first + 2 do
            local race = schedule.race(raceNo)
            if field(raceNo) then
                local when = now < race.startsAt and ('starts in %d s'):format(race.startsAt - now)
                    or ('running, result in %d s'):format(math.max(race.endsAt - now, 0))
                lines[#lines + 1] = ('Race %d (%s): %s'):format(race.displayNo, M.gradeName(race.grade), when)
            end
        end
        return lines
    end

    function api.entrants(displayNo)
        local raceNo = api.find(displayNo)
        local current = raceNo and field(raceNo)
        if not current then return {} end
        local lines = { ('Race %d, %s:'):format(displayNo, current.weather == 6 and 'rain' or 'sunshine') }
        for lane = 1, 8 do
            local bird = current.chocobos[lane]
            lines[#lines + 1] = ('%d. %s  STR %d END %d DSC %d RCP %d'):format(lane, bird.name,
                bird.stats.str, bird.stats['end'], bird.stats.dsc, bird.stats.rcp)
        end
        return lines
    end

    -- a shown race number near now, as an internal race number
    function api.find(displayNo)
        local current = schedule.raceNoAt(clock())
        for raceNo = current + 2, current - 20, -1 do
            if schedule.race(raceNo).displayNo == displayNo then return raceNo end
        end
    end

    function api.results(count)
        local current, lines = schedule.raceNoAt(clock()), {}
        for raceNo = current, current - 20, -1 do
            if #lines >= count then break end
            local result = service.getResult(raceNo) -- completed races only
            local entered = result and field(raceNo)
            if entered then
                local first, second = result.finishOrder[1], result.finishOrder[2]
                lines[#lines + 1] = ('Race %d: 1st No.%d %s, 2nd No.%d %s'):format(schedule.race(raceNo).displayNo,
                    first, entered.chocobos[first].name, second, entered.chocobos[second].name)
            end
        end
        return lines
    end

    return api
end

function M.gradeName(grade)
    return ({ [11] = 'Altana Cup II', [12] = 'C1', [13] = 'C2', [14] = 'C3', [15] = 'C4' })[grade] or ('grade ' .. grade)
end

-- state 2 opens the board, -1 shows "Preparations for the next race are underway"
function M.openBoard(player, eventId, weather, state, now)
    player:startEvent(eventId, weather,
        math.floor(player:getXPos() * 1000), math.floor(player:getZPos() * 1000), math.floor(player:getYPos() * 1000),
        player:getRotPos() * 16, 0, now - VANADIEL_EPOCH, state)
end

-- npc script entry points; chocoboRacingCircuit is nil while racing is off or unavailable
function M.onTrigger(player, eventId)
    if chocoboRacingCircuit then
        chocoboRacingCircuit.toteboardTrigger(player, eventId)
    else
        M.openBoard(player, eventId, 1, -1, os.time())
    end
end

function M.onEventUpdate(player, option)
    if chocoboRacingCircuit then chocoboRacingCircuit.toteboardUpdate(player, option) end
end

return M
