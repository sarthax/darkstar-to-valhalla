-- Chocobo racing: betting counters, quinella tickets, odds and settlement.
-- Rules and event layouts adapted from LandSandBoat scripts/globals/hobbies/chocobo_racing/betting.lua (GNU GPL, 5f77448970).
-- The durable wager row (circuit_wager) is the authority for a ticket. The item only carries its serial plus the
-- client-visible fields, which must match the row. Event ids are the client's own (zone 70 ROM4/0/75.DAT).
local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local mutation = dofile(dir .. 'betting_mutation.lua')
local M = {}

M.TICKET_ITEM = 2479
M.QUILL_PRICE = 100
M.MAX_QUILLS = 999
M.PAYOUT_SHARE = 75      -- gil back per 100 gil bet on the race
M.NO_BET = 50000
M.GRACE_RACES = 672
M.PAIRS = 28
M.GIL_CAP = 999999999
M.SERIAL_AT = 9          -- 1-based byte of the 4-byte serial inside the 24 byte extra data (client leaves it zero)
M.RECOVERY_AGE = 60

-- npc id - 17064070 + 1. menu / closed / ticket events, attendant color.
M.COUNTERS = {
    { menu = 212, closed = 217, ticket = 221, color = 0 }, { menu = 213, closed = 218, ticket = 222, color = 1 },
    { menu = 214, closed = 219, ticket = 223, color = 2 }, { menu = 215, closed = 220, ticket = 224, color = 3 },
    { menu = 228, closed = 229, ticket = 230, color = 0 }, { menu = 267, closed = 268, ticket = 269, color = 1 },
    { menu = 271, closed = 272, ticket = 273, color = 2 }, { menu = 275, closed = 276, ticket = 277, color = 3 },
    { menu = 279, closed = 280, ticket = 281, color = 0 }, { menu = 283, closed = 284, ticket = 285, color = 1 },
    { menu = 287, closed = 288, ticket = 289, color = 2 }, { menu = 291, closed = 292, ticket = 293, color = 3 },
    { menu = 295, closed = 296, ticket = 297, color = 0 }, { menu = 300, closed = 301, ticket = 302, color = 1 },
    { menu = 304, closed = 305, ticket = 306, color = 2 }, { menu = 308, closed = 309, ticket = 310, color = 3 },
    { menu = 312, closed = 313, ticket = 314, color = 0 }, { menu = 316, closed = 317, ticket = 318, color = 1 },
    { menu = 320, closed = 321, ticket = 322, color = 2 }, { menu = 324, closed = 325, ticket = 326, color = 3 },
}
M.COUNTER_FIRST_NPC = 17064070

local OP = { PADDOCK = 0, PICK = 1, BUY = 2, LEAVE = 3, BOARD = 4 }
M.BUY = { SOLD = 1, CLOSED = 2, ERROR = 3 }
M.STATUS = { ERROR = 0, WINNER = 1, LOSER = 2, EXPIRED = 3 }
M.OPTION = { COLLECT = 1, KEEP = 2, DISPOSE = 3 }
local VOID_RACE = { missed = true, unavailable = true, quarantined = true }
local POOL = "('issued','paywin_try','payref_try','dispose_try','paid','refunded','disposed')"
local UNCERTAIN = "('charge_try','issue_try','void_try','paywin_try','payref_try','dispose_try')"

local function int(value)
    assert(type(value) == 'number' and value % 1 == 0 and math.abs(value) < 2 ^ 53, 'integer out of range')
    return ('%.0f'):format(value)
end

-- 1..28, the order the tote board lists pairs of 0-based lanes
function M.pairOf(a, b)
    local low, high = math.min(a, b), math.max(a, b)
    return low * (15 - low) / 2 + high - low
end

-- 24 byte extra data. bytes 1-6 follow the client's slip layout, bytes 9-12 hold the serial.
function M.encodeTicket(displayNo, grade, laneL, laneR, quills, serial)
    local head = displayNo % 262144 + (grade % 64) * 262144 + laneL * 16777216 + laneR * 268435456
    local data = {}
    for i = 1, 24 do data[i] = 0 end
    for i = 0, 3 do data[1 + i] = math.floor(head / 256 ^ i) % 256 end
    data[5], data[6] = quills % 256, math.floor(quills / 256) % 4
    for i = 0, 3 do data[M.SERIAL_AT + i] = math.floor(serial / 256 ^ i) % 256 end
    return data
end

function M.decodeTicket(data)
    local head = data[1] + data[2] * 256 + data[3] * 65536 + data[4] * 16777216
    return {
        displayNo = head % 262144, grade = math.floor(head / 262144) % 64,
        laneL = math.floor(head / 16777216) % 16, laneR = math.floor(head / 268435456) % 16,
        quills = data[5] + (data[6] % 4) * 256,
        serial = data[M.SERIAL_AT] + data[M.SERIAL_AT + 1] * 256 + data[M.SERIAL_AT + 2] * 65536
            + data[M.SERIAL_AT + 3] * 16777216,
    }
end

-- deps: schedule, field(raceNo), service{getRace,getResult}, clock(), query(sql), showPaddock(player,bird,first,weather,last),
--       epoch (Vana'diel epoch, unix seconds), print(optional)
function M.new(deps)
    local schedule, field, service, clock, query = deps.schedule, deps.field, deps.service, deps.clock, deps.query
    local api = {}
    local pools, cached, stash, menus = {}, {}, {}, {}

    local function rows(sql) return (query(sql)) end
    local function changed(sql) local _, n = query(sql); return n == 1 end
    local function log(text) if deps.print then deps.print('Chocobo betting: ' .. text) end end

    ---- pools and odds ---------------------------------------------------------------------------------------------
    local function poolOf(raceNo)
        if pools[raceNo] then return pools[raceNo] end
        local pool = {}
        for pair = 1, M.PAIRS do pool[pair] = 0 end
        for _, row in ipairs(rows(('SELECT pair, SUM(quills) AS q FROM circuit_wager WHERE race_no = %s AND state IN %s GROUP BY pair')
            :format(int(raceNo), POOL))) do
            pool[tonumber(row.pair)] = tonumber(row.q)
        end
        pools[raceNo] = pool
        cached[#cached + 1] = raceNo
        if #cached > 8 then pools[table.remove(cached, 1)] = nil end
        return pool
    end

    -- Invalidate even when an issued-state acknowledgement is lost.
    local function invalidatePool(raceNo)
        pools[raceNo] = nil
    end

    -- gil paid per quill on each pair: 75% of the quills on the race, split between the quills on the pair
    function api.odds(raceNo)
        local pool, total, odds = poolOf(raceNo), 0, {}
        for pair = 1, M.PAIRS do total = total + pool[pair] end
        for pair = 1, M.PAIRS do
            odds[pair] = M.NO_BET
            if pool[pair] > 0 then
                odds[pair] = math.min(math.floor(M.PAYOUT_SHARE * total / pool[pair]), M.NO_BET - 1)
            end
        end
        return odds
    end

    function api.totals(raceNo)
        local pool, total = poolOf(raceNo), 0
        for pair = 1, M.PAIRS do total = total + pool[pair] end
        return total, pool
    end

    ---- races ------------------------------------------------------------------------------------------------------
    -- the race a counter of this color is selling right now, and its number
    local function selling(color)
        local now = clock()
        local base = schedule.raceNoAt(now)
        for raceNo = base, base + 2 do
            local race = schedule.race(raceNo)
            if race.color == color and now >= race.bettingOpensAt and now < race.bettingClosesAt and field(raceNo) then
                return race, raceNo
            end
        end
    end
    api.selling = selling

    local function loadWager(serial)
        local row = rows('SELECT serial, race_no, pair, quills, cost, buyer, state, payout, redeemer FROM circuit_wager WHERE serial = '
            .. int(serial))[1]
        if not row then return nil end
        for _, name in ipairs({ 'serial', 'race_no', 'pair', 'quills', 'cost', 'buyer', 'payout', 'redeemer' }) do
            row[name] = row[name] and tonumber(row[name]) or nil
        end
        return row
    end

    -- what a sold ticket is worth now: undecided | void | expired | { status, first, second, perQuill }
    local function judge(wager)
        local now, raceNo = clock(), wager.race_no
        if now < schedule.race(raceNo).endsAt then return 'undecided' end
        if schedule.raceNoAt(now) - raceNo > M.GRACE_RACES then return 'expired' end
        local result = service.getResult(raceNo) -- completed races only
        if not result then
            local record = service.getRace(raceNo)
            return record and VOID_RACE[record.status] and 'void' or 'undecided'
        end
        local first, second = result.finishOrder[1] - 1, result.finishOrder[2] - 1
        local winning = M.pairOf(first, second)
        local pool = poolOf(raceNo)
        local perQuill = pool[winning] > 0 and api.odds(raceNo)[winning] or nil
        if wager.pair ~= winning then return { status = M.STATUS.LOSER, first = first, second = second } end
        if not perQuill or perQuill >= M.NO_BET then return 'void' end
        return { status = M.STATUS.WINNER, first = first, second = second, perQuill = perQuill }
    end
    api.judge = judge

    -- gil per quill on the winning pair of a result (0 when nobody bet it), for the spectator payout answer
    function api.quinellaPayout(raceNo, result)
        local winning = M.pairOf(result.finishOrder[1] - 1, result.finishOrder[2] - 1)
        local odds = api.odds(raceNo)[winning]
        return odds < M.NO_BET and odds or 0
    end

    ---- purchase ---------------------------------------------------------------------------------------------------
    local function ticketExists(charid, serial)
        local at = M.SERIAL_AT
        local bytes = ''
        for i = 0, 3 do bytes = bytes .. ('%02x'):format(math.floor(serial / 256 ^ i) % 256) end
        return #rows(("SELECT 1 AS x FROM char_inventory WHERE charid = %s AND itemId = %d AND SUBSTRING(extra, %d, 4) = X'%s' LIMIT 1")
            :format(int(charid), M.TICKET_ITEM, at, bytes)) > 0
    end

    local function ticketMatches(charid, serial, data)
        local hex = {}
        for i = 1, #data do hex[i] = ('%02x'):format(data[i]) end
        local found = rows(("SELECT quantity FROM char_inventory WHERE charid = %s AND location = 0 AND itemId = %d AND extra = X'%s'")
            :format(int(charid), M.TICKET_ITEM, table.concat(hex)))
        return #found == 1 and tonumber(found[1].quantity) == 1 and ticketExists(charid, serial)
    end

    -- Compare both authoritative online memory and persisted gil. DSP's delGil Boolean alone
    -- does not prove the database write succeeded (UpdateItem returns the item ID on SQL failure).
    local function gilMatches(player, amount)
        local row = rows(('SELECT quantity FROM char_inventory WHERE charid = %s AND location = 0 AND slot = 0 AND itemId = 65535')
            :format(int(player:getID())))[1]
        return row ~= nil and tonumber(row.quantity) == amount and player:getGil() == amount
    end

    local function transition(serial, from, to, extra)
        return changed(('UPDATE circuit_wager SET state = \'%s\', updated = %s%s WHERE serial = %s AND state = \'%s\'')
            :format(to, int(clock()), extra or '', int(serial), from))
    end

    local function mutate(serial, from, intent, final, extra, effect, verify)
        local ok, phase = mutation.run(
            function() return transition(serial, from, intent, extra) end,
            effect, verify,
            function() return transition(serial, intent, final) end)
        if not ok then
            log(('wager %.0f %s failed at %s; do not replay an intent state'):format(serial, intent, phase))
        end
        return ok
    end

    -- returns BUY result and an optional item id for a full inventory
    function api.buy(player, counter, laneA, laneB, quills, expectedRaceNo)
        local now = clock()
        local race, raceNo = selling(counter.color)
        if not race or (expectedRaceNo and raceNo ~= expectedRaceNo) or now >= race.bettingClosesAt then
            return M.BUY.CLOSED
        end
        local cost = quills * M.QUILL_PRICE
        if laneA == laneB or laneA < 0 or laneB < 0 or laneA > 7 or laneB > 7 or quills < 1 or quills > M.MAX_QUILLS
            or laneA % 1 ~= 0 or laneB % 1 ~= 0 or quills % 1 ~= 0 or player:getGil() < cost then
            return M.BUY.ERROR
        end
        if player:getFreeSlotsCount() < 1 then return M.BUY.ERROR, M.TICKET_ITEM end
        local pair, charid, before = M.pairOf(laneA, laneB), player:getID(), player:getGil()
        if not gilMatches(player, before) then return M.BUY.ERROR end
        local unresolved = rows(('SELECT 1 AS x FROM circuit_wager WHERE buyer = %s AND state IN %s LIMIT 1'):format(int(charid), UNCERTAIN))
        if #unresolved > 0 then
            player:PrintToPlayer('Chocobo betting: an uncertain purchase needs administrator review before another wager.')
            return M.BUY.ERROR
        end
        local ok, serial = pcall(function()
            query(('INSERT INTO circuit_wager (race_no, pair, quills, cost, buyer, state, created, updated) VALUES (%s,%d,%d,%d,%s,\'pending\',%s,%s)')
                :format(int(raceNo), pair, quills, cost, int(charid), int(now), int(now)))
            return tonumber(rows('SELECT LAST_INSERT_ID() AS id')[1].id)
        end)
        if not ok or not serial or serial < 1 or serial > 4294967295 or serial % 1 ~= 0 then
            log('purchase refused: database or unrepresentable ticket serial')
            return M.BUY.ERROR
        end
        if clock() >= race.bettingClosesAt then return M.BUY.CLOSED end
        if not mutate(serial, 'pending', 'charge_try', 'charged', nil,
            function() return player:delGil(cost) end,
            function(result) return result == true and gilMatches(player, before - cost) end) then
            return M.BUY.ERROR
        end
        -- A charged row has never attempted issuance, so it alone can be safely refunded.
        if clock() >= race.bettingClosesAt then return M.BUY.CLOSED end
        invalidatePool(raceNo)
        local data = M.encodeTicket(race.displayNo, race.grade, math.min(laneA, laneB), math.max(laneA, laneB), quills, serial)
        if not mutate(serial, 'charged', 'issue_try', 'issued', nil,
            function() return player:addItemExData(M.TICKET_ITEM, data) end,
            function(result)
                return result == true and ticketMatches(charid, serial, data) and clock() < race.bettingClosesAt
            end) then
            return M.BUY.ERROR
        end
        return M.BUY.SOLD
    end

    ---- recovery: only a confirmed debit with no issuance intent is automatically refundable ------------------------
    function api.recover(player)
        local charid, refunded, now = player:getID(), 0, clock()
        for _, row in ipairs(rows(('SELECT serial, cost FROM circuit_wager WHERE buyer = %s AND state = \'charged\' AND created <= %s ORDER BY serial LIMIT 24')
            :format(int(charid), int(now - M.RECOVERY_AGE)))) do
            local serial, amount, before = tonumber(row.serial), tonumber(row.cost), player:getGil()
            -- Presence of a ticket contradicts this state; keep it for operator inspection.
            if not ticketExists(charid, serial) and before + amount <= M.GIL_CAP and gilMatches(player, before) then
                if mutate(serial, 'charged', 'void_try', 'void',
                    (', redeemer = %s, payout = %s'):format(int(charid), int(amount)),
                    function() player:addGil(amount) end,
                    function() return gilMatches(player, before + amount) end) then
                    refunded = refunded + amount
                end
            end
        end
        pcall(query, ('UPDATE circuit_wager SET state = \'void\', updated = %s WHERE buyer = %s AND state = \'pending\' AND created <= %s')
            :format(int(now), int(charid), int(now - 3600)))
        local row = rows(('SELECT COUNT(*) AS n FROM circuit_wager WHERE (buyer = %s OR redeemer = %s) AND state IN %s')
            :format(int(charid), int(charid), UNCERTAIN))[1]
        local unresolved = tonumber(row.n)
        if unresolved > 0 then
            player:PrintToPlayer(('Chocobo betting: %d uncertain operation(s) need administrator review; no automatic replay.'):format(unresolved))
        end
        return 0, refunded, unresolved
    end

    ---- operator resolution: the only write path out of an uncertain state ------------------------------------------------
    -- An administrator who has checked the character's gil, inventory and the economic records states what actually
    -- happened. Every attempt is written to circuit_wager_audit (append-only) before the guarded state change.
    local RESOLUTIONS = {
        charge_try = { void = true, charged = true },
        issue_try = { issued = true, charged = true },
        void_try = { void = true, charged = true },
        paywin_try = { paid = true, issued = true },
        payref_try = { refunded = true, issued = true },
        dispose_try = { disposed = true, issued = true },
    }

    function api.unresolved(limit)
        local lines = {}
        for _, row in ipairs(rows(('SELECT serial, race_no, pair, quills, cost, buyer, state FROM circuit_wager WHERE state IN %s ORDER BY serial LIMIT %d')
            :format(UNCERTAIN, int(limit or 20)))) do
            lines[#lines + 1] = ('#%s race %s pair %s x%s cost %s buyer %s: %s'):format(row.serial, row.race_no, row.pair, row.quills, row.cost, row.buyer, row.state)
        end
        return lines
    end

    -- operator: { id, name }. Returns ok, message.
    function api.resolve(operator, serial, to, note)
        serial = tonumber(serial)
        note = tostring(note or ''):gsub('[^%w%s%.,:;_%-]', ''):sub(1, 200)
        if not serial or serial % 1 ~= 0 or serial < 1 or #note < 10 then
            return false, 'Usage: resolve <serial> <new state> <note of at least 10 characters naming the evidence checked>.'
        end
        if not pcall(query, 'SELECT 1 FROM circuit_wager_audit LIMIT 1') then
            return false, 'circuit_wager_audit is missing (import 003_betting.sql); nothing changed.'
        end
        local wager = rows(('SELECT state, race_no FROM circuit_wager WHERE serial = %s'):format(int(serial)))[1]
        if not wager then return false, 'No such wager.' end
        local from = wager.state
        if not (RESOLUTIONS[from] and RESOLUTIONS[from][to]) then
            return false, ('Wager %d is %s; it cannot be resolved to %s.'):format(serial, from, tostring(to))
        end
        local name = tostring(operator.name or ''):gsub('[^%w_]', ''):sub(1, 16)
        local inserted = pcall(query, ('INSERT INTO circuit_wager_audit (serial, from_state, to_state, operator, operator_name, note, at) VALUES (%s,\'%s\',\'%s\',%s,\'%s\',\'%s\',%s)')
            :format(int(serial), from, to, int(operator.id), name, note, int(clock())))
        if not inserted then return false, 'Audit record could not be written; nothing changed.' end
        if not transition(serial, from, to) then
            return false, ('Wager %d changed since it was read; nothing changed (audit entry kept).'):format(serial)
        end
        invalidatePool(tonumber(wager.race_no))
        log(('wager %d %s -> %s by operator %s: %s'):format(serial, from, to, name, note))
        return true, ('Wager %d: %s -> %s recorded.'):format(serial, from, to)
    end

    ---- redemption -------------------------------------------------------------------------------------------------
    -- What a traded ticket is. Returns nil when the trade is not exactly one ticket. Otherwise { serial, wager?, verdict }.
    function api.read(player, trade)
        if not trade or trade:getSlotCount() ~= 1 or trade:getItemCount() ~= 1 or not trade:hasItemQty(M.TICKET_ITEM, 1) then
            return nil
        end
        local ticket = M.decodeTicket(trade:getItem(0):getExData())
        return api.readData(player, ticket)
    end

    function api.readData(player, ticket)
        local out = { ticket = ticket, serial = ticket.serial, verdict = 'error' }
        if ticket.laneL > 7 or ticket.laneR > 7 or ticket.laneL == ticket.laneR or ticket.quills < 1 or ticket.quills > M.MAX_QUILLS then return out end
        local wager = ticket.serial > 0 and loadWager(ticket.serial) or nil
        if not wager then return out end
        local race = schedule.race(wager.race_no)
        if wager.pair ~= M.pairOf(ticket.laneL, ticket.laneR) or wager.quills ~= ticket.quills
            or race.displayNo ~= ticket.displayNo or race.grade ~= ticket.grade then
            return out -- stale or altered: the row says something else
        end
        out.wager = wager
        if wager.state == 'issued' then out.verdict = judge(wager) end
        return out
    end

    -- The native read-only snapshot validates the current trade rather than keeping the
    -- stack-local Lua trade userdata from onTrade. Re-check the exact serial and fields at finish.
    local function currentTicket(player, serial)
        local data = player:getChocobetTrade()
        if not data then return nil end
        local read = api.readData(player, M.decodeTicket(data))
        if read.serial ~= serial or not read.wager or read.verdict == 'error' then return nil end
        return read
    end

    local function settle(player, wager, intent, amount, final)
        local charid, before = player:getID(), player:getGil()
        if not gilMatches(player, before) or before + amount > M.GIL_CAP or not ticketExists(charid, wager.serial) then return false end
        return mutate(wager.serial, 'issued', intent, final,
            (', redeemer = %s, payout = %s'):format(int(charid), int(amount)),
            function()
                player:tradeComplete()
                if ticketExists(charid, wager.serial) then return false end
                if amount > 0 then player:addGil(amount) end
                return true
            end,
            function(result)
                return result == true and not ticketExists(charid, wager.serial) and gilMatches(player, before + amount)
            end)
    end

    -- the ticket counter's reply: startEvent parameters, or nil to say nothing (not decided yet)
    function api.ticketEvent(player, counter, trade)
        stash[player:getID()] = nil
        local read = api.read(player, trade)
        if not read then return nil end
        local wager, verdict = read.wager, read.verdict
        if verdict == 'undecided' then return 'undecided' end
        local status, first, second, winnings = M.STATUS.ERROR, 0, 0, 0
        if verdict == 'expired' then
            status = M.STATUS.EXPIRED
        elseif type(verdict) == 'table' then
            status, first, second = verdict.status, verdict.first, verdict.second
            winnings = verdict.perQuill and verdict.perQuill * wager.quills or 0
        end
        local race = wager and schedule.race(wager.race_no)
        if wager and (verdict == 'void' or verdict == 'expired' or type(verdict) == 'table') then
            stash[player:getID()] = { serial = wager.serial, verdict = verdict, counterMenu = counter.menu }
        end
        return { counter.ticket, winnings, race and race.displayId or 0, first, second, status }, verdict, wager
    end

    function api.ticketResult(player, counter)
        local held = stash[player:getID()]
        local read = held and held.counterMenu == counter.menu and currentTicket(player, held.serial)
        if not read then return nil end
        local verdict = read.verdict
        if type(verdict) ~= 'table' then return nil end
        return verdict.perQuill and verdict.perQuill or 0, verdict.first + 1, verdict.second + 1, verdict.second, verdict.status
    end

    -- the event is over: the player chose COLLECT, KEEP or DISPOSE
    function api.ticketFinish(player, option, counter)
        local held = stash[player:getID()]
        stash[player:getID()] = nil
        if not held or held.counterMenu ~= counter.menu then return end
        local read = currentTicket(player, held.serial)
        if not read or read.wager.state ~= 'issued' then return end
        local wager, verdict = read.wager, read.verdict
        if verdict == 'void' then
            local cost = wager.cost
            if player:getGil() + cost <= M.GIL_CAP and settle(player, wager, 'payref_try', cost, 'refunded') then
                player:PrintToPlayer(('The race was not run. Your %d gil was returned.'):format(cost))
            end
        elseif type(verdict) == 'table' and verdict.status == M.STATUS.WINNER and option == M.OPTION.COLLECT then
            local amount = verdict.perQuill * wager.quills
            if player:getGil() + amount <= M.GIL_CAP then
                if settle(player, wager, 'paywin_try', amount, 'paid') then
                    player:PrintToPlayer(('You receive %d gil.'):format(amount))
                end
            else
                player:PrintToPlayer('You cannot carry that much gil.')
            end
        elseif (verdict == 'expired' or (type(verdict) == 'table' and verdict.status == M.STATUS.LOSER)) and option == M.OPTION.DISPOSE then
            settle(player, wager, 'dispose_try', 0, 'disposed')
        end
    end

    ---- the counter menu -------------------------------------------------------------------------------------------
    function api.counterUpdate(player, counter, option)
        local op = option % 8
        local laneA, laneB = math.floor(option / 8) % 16, math.floor(option / 128) % 16
        local quills = math.floor(option / 2048) % 4096
        local race, raceNo = selling(counter.color)
        local menu = menus[player:getID()]
        if not race or not menu or menu.counterMenu ~= counter.menu or menu.raceNo ~= raceNo then
            if op == OP.BUY then player:updateEvent(M.BUY.CLOSED) elseif op == OP.LEAVE then player:updateEvent(-1) end
            return
        end
        local current = field(raceNo)
        local weather = current.weather
        local closesIn = math.max(race.bettingClosesAt - clock(), 0)
        local valid = laneA ~= laneB and laneA < 8 and laneB < 8
        if op == OP.PADDOCK and laneA < 8 then
            deps.showPaddock(player, current.chocobos[laneA + 1], 2, weather, counter.color * 16 + laneA * 2)
        elseif op == OP.BOARD then
            player:updateEvent(closesIn, clock() - deps.epoch, 0, 0, 0, closesIn, weather, counter.color)
        elseif op == OP.PICK and valid then
            local odds = api.odds(raceNo)[M.pairOf(laneA, laneB)]
            local slip = race.displayId + math.min(laneA, laneB) * 16777216 + math.max(laneA, laneB) * 268435456
            player:updateEvent(slip, 1, odds, odds, 0, 0, weather, counter.color)
        elseif op == OP.LEAVE then
            player:updateEvent(math.floor(closesIn / 60), closesIn % 60, 0, 0, 0, 0, weather, counter.color)
        elseif op == OP.BUY then
            local result, extra = api.buy(player, counter, laneA, laneB, quills, menu.raceNo)
            player:updateEvent(extra or result, quills, quills * M.QUILL_PRICE, 0, 0, 0, weather, counter.color)
        end
    end

    function api.counterTrigger(player, counter)
        pcall(api.recover, player)
        menus[player:getID()] = nil
        local race, raceNo = selling(counter.color)
        if not race then player:startEvent(counter.closed); return end
        menus[player:getID()] = { counterMenu = counter.menu, raceNo = raceNo }
        player:startEvent(counter.menu, race.displayId, math.floor(player:getXPos() * 1000), math.floor(player:getZPos() * 1000),
            math.floor(player:getYPos() * 1000), player:getRotPos() * 16, 0, field(raceNo).weather, counter.color)
    end

    function api.closeMenu(player, counter)
        local menu = menus[player:getID()]
        if menu and menu.counterMenu == counter.menu then menus[player:getID()] = nil end
    end

    return api
end

return M
