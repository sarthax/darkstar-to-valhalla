-- What players can see of the recurring races: tote boards, entrant packets, announcements and queries.
-- Adapted from LandSandBoat scripts/globals/hobbies/chocobo_racing/{toteboard,announcements}.lua (GNU GPL, commit 5f77448970).
-- Read only. Results are only ever shown for completed races. No bets exist, so every pair shows "no bet".
--
-- Client ids were checked against the installed client's zone 70 files (dialog ROM4/1/15.DAT, events ROM4/0/75.DAT):
-- every text id is LandSandBoat's minus 33; events 333-337 are on the five tote board npcs.
local bit = require('bit')
local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local betting = dofile(dir .. 'betting.lua')
local playback = dofile(dir .. 'playback.lua')

local M = {}

local VANADIEL_EPOCH = 1009810800
local NO_BET = 50000
local TEXT = {
    PROCEED_TO_GRANDSTAND = 9183,
    BETS_OPEN             = 9288, -- client ids: LandSandBoat 9321-9324 minus 33
    BETS_ATTENDANT        = 9289,
    BETS_CLOSING          = 9290,
    BETS_CLOSING_END      = 9291,
    RACE_STARTING         = 9292,
    RACE_STARTING_END     = 9293,
    RACE_NOT_DECIDED      = 9455,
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

-- 0x073, the 68 bytes after the header: 28 quinella pairs. odds (1..28) default to "no bet"
function M.oddsPayload(param, grade, shownNo, odds)
    local words = {}
    for i = 1, 28 do words[i] = u16(odds and odds[i] or NO_BET) end
    return u32(param) .. u32(grade * 0x40000 + shownNo % 0x40000) .. zeros(4) .. table.concat(words)
end

function M.showPaddock(player, bird, first, weather, last)
    player:updateEventString(bird.name, bird.name, bird.name, bird.name)
    player:updateEvent(first, 0, bird.orders, bird.item, statWord(bird.stats), dnaWord(bird), weather, last)
end

-- schedule: recurring/schedule.lua instance. service: getRace/getResult. clock: unix seconds.
function M.new(schedule, service, clock, options)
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
        M.showPaddock(player, current.chocobos[lane + 1], 6, 1, lane * 2)
    end

    -- packet 0x09B: kind 1 asks for odds (answer 0x073), kind 2 for the entrant list (answer 0x074)
    function api.request(param, kind)
        if param < 0 or param > 3 then return nil end
        local race = schedule.race(raceOfColor(param))
        if kind == 1 then
            local odds = api.betting and api.betting.odds(race.raceNo)
            return 0x73, { M.oddsPayload(param, race.grade, race.displayNo, odds) }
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
            elseif event.kind == 'betting_opened' then
                player:messageText(master, TEXT.BETS_OPEN, false, 5)
                player:messageSpecialFrom(master, nameId, race.displayNo, nameId, (race.raceNo + 1) % 4, 0, false)
                player:messageSpecialFrom(master, TEXT.BETS_ATTENDANT, race.displayNo, nameId, race.color, 0, false)
            else
                player:messageText(master, TEXT.BETS_CLOSING, false, 5)
                player:messageSpecialFrom(master, nameId, race.displayNo, nameId, 0, 0, false)
                player:messageText(master, TEXT.BETS_CLOSING_END, false, 5)
                player:messageText(master, TEXT.PROCEED_TO_GRANDSTAND, false, 5)
            end
        end
    end

    -- Grandstand playback of the race that just started, for players already seated in the grandstand. Off unless the
    -- chocobo_racing_spectator setting is on (the native binding does not exist otherwise). The session is built once
    -- from this race's stored field and result, so no callback can read another race.
    function api.spectate(raceNo, players)
        if not (options and options.spectator and chocoboRacingSpectate) then return 0 end
        local result, stored = service.getPlayback(raceNo)
        if not result or not stored then return 0 end
        local payout = api.betting and api.betting.quinellaPayout(raceNo, result) or 0
        local session = playback.session(schedule.race(raceNo), stored, result, payout, options.simulatorSeed)
        local started = 0
        for _, player in pairs(players) do
            if chocoboRacingSpectate(player:getID(), session) then
                started = started + 1
                -- Records of Eminence "Chocobo Races": a race shown to a player in the stands counts
                if roeOnEvent then roeOnEvent(player, 'chocoboRace') end
            end
        end
        return started
    end

    -- Zone-wide calls for the two edges that do not invite betting or signups, which do not exist yet.
    function api.announce(events)
        for _, event in ipairs(events) do
            local bettingCall = api.betting and event.kind == 'betting_opened'
            local closingCall = event.kind == 'betting_closing_notice'
            if (event.kind == 'race_started' or closingCall or bettingCall)
                and not event.recovered and event.observedAt - event.at <= 5 then
                local anchor = GetNPCByID(NPC.TIMEKEEPER)
                if anchor then
                    local players = anchor:getZone():getPlayers()
                    say(players, event)
                    if event.kind == 'race_started' then
                        if chocoboSpectators then
                            local cheered, why = pcall(chocoboSpectators.cheer)
                            if not cheered then print('Chocobo racing cheers failed: ' .. tostring(why)) end
                        end
                        local ok, problem = pcall(api.spectate, event.raceNo, players)
                        if not ok then print('Chocobo racing spectator failed: ' .. tostring(problem)) end
                    end
                end
            end
        end
    end

    -- The race the grandstand spectators talk about, and its finish order once it has ended.
    function api.spectatorRace()
        local raceNo = schedule.raceNoAt(clock())
        local race = schedule.race(raceNo)
        local result = clock() >= race.endsAt and service.getResult(raceNo)
        return raceNo, race.displayNo, result and result.finishOrder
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

    -- Betting needs its table (sql/slices/chocobo-racing/003_betting.sql). Without it counters stay closed.
    if options and options.query then
        local ok, admitted = pcall(function()
            local version = options.query("SELECT schema_version FROM circuit_schema_version WHERE component = 'chocobo-betting'")
            local engine = options.query("SELECT ENGINE AS engine FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'circuit_wager'")
            return version[1] and tonumber(version[1].schema_version) == 2 and engine[1] and engine[1].engine == 'InnoDB'
        end)
        if ok and admitted then
            api.betting = betting.new({ schedule = schedule, field = field, service = service, clock = clock, query = options.query,
                showPaddock = M.showPaddock, epoch = VANADIEL_EPOCH, print = print })
        else
            print('Chocobo racing: betting schema v2 or InnoDB admission failed; counters stay closed (do not upgrade unresolved v1 rows)')
        end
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

-- betting counter npc entry points. index is the counter's place in betting.COUNTERS. Any failure leaves the counter
-- closed or the sale refused; nothing is charged unless the wager was recorded.
local function bettingApi()
    return chocoboRacingCircuit and chocoboRacingCircuit.betting
end

local function guarded(label, fn, ...)
    local r = { pcall(fn, ...) }
    if not r[1] then print(('Chocobo betting %s failed: %s'):format(label, tostring(r[2]))) end
    return unpack(r, 1, 6)
end

function M.onCounterTrigger(player, index)
    local counter = betting.COUNTERS[index]
    local api = bettingApi()
    if not (api and guarded('trigger', api.counterTrigger, player, counter)) then player:startEvent(counter.closed) end
end

function M.onCounterTrade(player, npc, trade, index)
    local counter, api = betting.COUNTERS[index], bettingApi()
    if not api then return end
    local ok, params, verdict = guarded('trade', api.ticketEvent, player, counter, trade)
    if not ok or params == nil then return end
    if params == 'undecided' then
        player:messageText(npc, TEXT.RACE_NOT_DECIDED, true, 2)
    elseif verdict == 'void' then
        guarded('refund', api.ticketFinish, player, 0, counter)
    else
        player:startEvent(params[1], params[2], params[3], params[4], params[5], params[6])
    end
end

function M.onCounterEventUpdate(player, csid, option, index)
    local counter, api = betting.COUNTERS[index], bettingApi()
    if not api then return end
    if csid == counter.ticket then
        local ok, payout, first, second, runnerUp, status = guarded('ticket', api.ticketResult, player, counter)
        if ok and payout then
            player:updateEvent(payout, first, second, runnerUp, status, 0, 0, 0)
        else
            player:updateEvent(0, 0, 0, 0, 0, 0, 0, 1)
        end
    elseif csid == counter.menu then
        if not guarded('menu', api.counterUpdate, player, counter, option) and option % 8 == 2 then
            player:updateEvent(betting.BUY.ERROR, 0, 0, 0, 0, 0, 1, counter.color)
        end
    end
end

function M.onCounterEventFinish(player, csid, option, index)
    local api = bettingApi()
    local counter = betting.COUNTERS[index]
    if api and csid == counter.ticket then guarded('finish', api.ticketFinish, player, option, counter)
    elseif api and csid == counter.menu then api.closeMenu(player, counter) end
end

return M
