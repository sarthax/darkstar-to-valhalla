-- Chocobo racing: betting counters, quinella tickets, odds and settlement.
-- Rules and event layouts adapted from LandSandBoat scripts/globals/hobbies/chocobo_racing/betting.lua (GNU GPL, 5f77448970).
-- The durable wager row (circuit_wager) is the authority for a ticket. The item only carries its serial plus the
-- client-visible fields, which must match the row. Event ids are the client's own (zone 70 ROM4/0/75.DAT).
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
local LIVE = "('pending','charged','void','claimvoid')" -- states that were never part of the pool
local FINAL = { claimwin = 'paid', claimrefund = 'refunded', claimvoid = 'void' }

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
    local pools, cached, stash = {}, {}, {}

    local function rows(sql) return (query(sql)) end
    local function changed(sql) local _, n = query(sql); return n == 1 end
    local function log(text) if deps.print then deps.print('Chocobo betting: ' .. text) end end

    ---- pools and odds ---------------------------------------------------------------------------------------------
    local function poolOf(raceNo)
        if pools[raceNo] then return pools[raceNo] end
        local pool = {}
        for pair = 1, M.PAIRS do pool[pair] = 0 end
        for _, row in ipairs(rows(('SELECT pair, SUM(quills) AS q FROM circuit_wager WHERE race_no = %s AND state NOT IN %s GROUP BY pair')
            :format(int(raceNo), LIVE))) do
            pool[tonumber(row.pair)] = tonumber(row.q)
        end
        pools[raceNo] = pool
        cached[#cached + 1] = raceNo
        if #cached > 8 then pools[table.remove(cached, 1)] = nil end
        return pool
    end

    -- the wager is already in the table: a pool that is not cached will read it from there
    local function addToPool(raceNo, pair, quills)
        local pool = pools[raceNo]
        if pool then pool[pair] = pool[pair] + quills end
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

    -- returns BUY result and an optional item id for a full inventory
    function api.buy(player, counter, laneA, laneB, quills)
        local now = clock()
        local race, raceNo = selling(counter.color)
        if not race or now >= race.bettingClosesAt then return M.BUY.CLOSED end
        local cost = quills * M.QUILL_PRICE
        if laneA == laneB or laneA < 0 or laneB < 0 or laneA > 7 or laneB > 7 or quills < 1 or quills > M.MAX_QUILLS
            or player:getGil() < cost then
            return M.BUY.ERROR
        end
        if player:getFreeSlotsCount() < 1 then return M.BUY.ERROR, M.TICKET_ITEM end
        local pair, charid = M.pairOf(laneA, laneB), player:getID()
        local ok, serial = pcall(function()
            query(('INSERT INTO circuit_wager (race_no, pair, quills, cost, buyer, state, created, updated) VALUES (%s,%d,%d,%d,%s,\'pending\',%s,%s)')
                :format(int(raceNo), pair, quills, cost, int(charid), int(now), int(now)))
            return tonumber(rows('SELECT LAST_INSERT_ID() AS id')[1].id)
        end)
        if not ok then log('purchase refused, database: ' .. tostring(serial)); return M.BUY.ERROR end

        local function unwind(state)
            pcall(query, ('UPDATE circuit_wager SET state = \'%s\', updated = %s WHERE serial = %s AND state IN (\'pending\',\'charged\')')
                :format(state, int(clock()), int(serial)))
        end
        player:delGil(cost)
        local recorded = pcall(function()
            assert(changed(('UPDATE circuit_wager SET state = \'charged\', updated = %s WHERE serial = %s AND state = \'pending\'')
                :format(int(now), int(serial))))
        end)
        if not recorded then -- still here, so put the gil back before anything else
            player:addGil(cost)
            unwind('void')
            return M.BUY.ERROR
        end
        if not player:addItemExData(M.TICKET_ITEM, M.encodeTicket(race.displayNo, race.grade, math.min(laneA, laneB),
            math.max(laneA, laneB), quills, serial)) then
            player:addGil(cost)
            unwind('void')
            return M.BUY.ERROR, M.TICKET_ITEM
        end
        local issued = pcall(function()
            assert(changed(('UPDATE circuit_wager SET state = \'issued\', updated = %s WHERE serial = %s AND state = \'charged\'')
                :format(int(now), int(serial))))
        end)
        if issued then
            addToPool(raceNo, pair, quills)
        else
            log(('wager %.0f left charged for recovery'):format(serial)) -- api.recover settles it on the player's next visit
        end
        return M.BUY.SOLD
    end

    ---- recovery (bounded): finish payouts that were claimed, settle sales that were interrupted ---------------------
    function api.recover(player)
        local charid, paid, refunded = player:getID(), 0, 0
        local now = clock()
        for _, row in ipairs(rows(('SELECT serial, state, payout FROM circuit_wager WHERE redeemer = %s AND state IN (\'claimwin\',\'claimrefund\',\'claimvoid\')')
            :format(int(charid)))) do
            local amount = tonumber(row.payout)
            if player:getGil() + amount <= M.GIL_CAP
                and changed(('UPDATE circuit_wager SET state = \'%s\', updated = %s WHERE serial = %s AND state = \'%s\'')
                    :format(FINAL[row.state], int(now), row.serial, row.state)) then
                player:addGil(amount)
                if row.state == 'claimwin' then paid = paid + amount else refunded = refunded + amount end
            end
        end
        for _, row in ipairs(rows(('SELECT serial, race_no, quills, cost, pair FROM circuit_wager WHERE buyer = %s AND state = \'charged\' AND created <= %s')
            :format(int(charid), int(now - M.RECOVERY_AGE)))) do
            local serial, raceNo = tonumber(row.serial), tonumber(row.race_no)
            if ticketExists(charid, serial) and now < schedule.race(raceNo).bettingClosesAt then
                if changed(('UPDATE circuit_wager SET state = \'issued\', updated = %s WHERE serial = %s AND state = \'charged\'')
                    :format(int(now), int(serial))) then
                    addToPool(raceNo, tonumber(row.pair), tonumber(row.quills))
                end
            elseif changed(('UPDATE circuit_wager SET state = \'claimvoid\', redeemer = %s, payout = cost, updated = %s WHERE serial = %s AND state = \'charged\'')
                :format(int(charid), int(now), int(serial))) then
                if player:getGil() + tonumber(row.cost) <= M.GIL_CAP then
                    player:addGil(tonumber(row.cost))
                    query(('UPDATE circuit_wager SET state = \'void\', updated = %s WHERE serial = %s AND state = \'claimvoid\''):format(int(now), int(serial)))
                    refunded = refunded + tonumber(row.cost)
                end
            end
        end
        pcall(query, ('UPDATE circuit_wager SET state = \'void\', updated = %s WHERE buyer = %s AND state = \'pending\' AND created <= %s')
            :format(int(now), int(charid), int(now - 3600)))
        return paid, refunded
    end

    ---- redemption -------------------------------------------------------------------------------------------------
    -- What a traded ticket is. Returns nil when the trade is not exactly one ticket. Otherwise { serial, wager?, verdict }.
    function api.read(player, trade)
        if not trade or trade:getSlotCount() ~= 1 or trade:getItemCount() ~= 1 or not trade:hasItemQty(M.TICKET_ITEM, 1) then
            return nil
        end
        local ticket = M.decodeTicket(trade:getItem(0):getExData())
        local wager = ticket.serial > 0 and loadWager(ticket.serial) or nil
        local out = { ticket = ticket, serial = ticket.serial, verdict = 'error' }
        if not wager then return out end
        local race = schedule.race(wager.race_no)
        if wager.pair ~= M.pairOf(ticket.laneL, ticket.laneR) or wager.quills ~= ticket.quills
            or race.displayNo ~= ticket.displayNo or race.grade ~= ticket.grade then
            return out -- stale or altered: the row says something else
        end
        out.wager = wager
        local mine = wager.state == 'issued' or ((wager.state == 'claimwin' or wager.state == 'claimrefund') and wager.redeemer == player:getID())
        if mine then out.verdict = judge(wager) end
        return out
    end

    -- claim, consume the ticket (tradeComplete: exactly one ticket was verified), pay, close; crashes between steps leave a claimed row that api.recover completes
    local function settle(player, wager, claim, amount, final)
        local charid, now = player:getID(), clock()
        if wager.state == 'issued' then
            if not changed(('UPDATE circuit_wager SET state = \'%s\', redeemer = %s, payout = %s, updated = %s WHERE serial = %s AND state = \'issued\'')
                :format(claim, int(charid), int(amount), int(now), int(wager.serial))) then
                return false -- somebody else got there first
            end
        end
        player:tradeComplete()
        player:addGil(amount)
        query(('UPDATE circuit_wager SET state = \'%s\', updated = %s WHERE serial = %s AND state = \'%s\'')
            :format(final, int(now), int(wager.serial), claim))
        return true
    end

    -- the ticket counter's reply: startEvent parameters, or nil to say nothing (not decided yet)
    function api.ticketEvent(player, counter, trade)
        local read = api.read(player, trade)
        if not read then return nil end
        local wager, verdict = read.wager, read.verdict
        stash[player:getID()] = nil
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
            stash[player:getID()] = { serial = wager.serial, verdict = verdict, counter = counter }
        end
        return { counter.ticket, winnings, race and race.displayId or 0, first, second, status }, verdict, wager
    end

    function api.ticketResult(player)
        local held = stash[player:getID()]
        local wager = held and loadWager(held.serial)
        if not wager then return nil end
        local verdict = judge(wager)
        if type(verdict) ~= 'table' then return nil end
        return verdict.perQuill and verdict.perQuill or 0, verdict.first + 1, verdict.second + 1, verdict.second, verdict.status
    end

    -- the event is over: the player chose COLLECT, KEEP or DISPOSE
    function api.ticketFinish(player, option)
        local held = stash[player:getID()]
        stash[player:getID()] = nil
        local wager = held and loadWager(held.serial)
        if not wager then return end
        local verdict = judge(wager) -- decided again here: the stash only says which ticket, never what it is worth
        if (wager.state ~= 'issued') and not ((wager.state == 'claimwin' or wager.state == 'claimrefund') and wager.redeemer == player:getID()) then
            return
        end
        if verdict == 'void' then
            local cost = wager.cost
            if player:getGil() + cost <= M.GIL_CAP and settle(player, wager, 'claimrefund', cost, 'refunded') then
                player:PrintToPlayer(('The race was not run. Your %d gil was returned.'):format(cost))
            end
        elseif type(verdict) == 'table' and verdict.status == M.STATUS.WINNER and option == M.OPTION.COLLECT then
            local amount = verdict.perQuill * wager.quills
            if player:getGil() + amount <= M.GIL_CAP then
                if settle(player, wager, 'claimwin', amount, 'paid') then
                    player:PrintToPlayer(('You receive %d gil.'):format(amount))
                end
            else
                player:PrintToPlayer('You cannot carry that much gil.')
            end
        elseif (verdict == 'expired' or (type(verdict) == 'table' and verdict.status == M.STATUS.LOSER)) and option == M.OPTION.DISPOSE then
            if wager.state == 'issued' and changed(('UPDATE circuit_wager SET state = \'disposed\', updated = %s WHERE serial = %s AND state = \'issued\'')
                :format(int(clock()), int(wager.serial))) then
                player:tradeComplete()
            end
        end
    end

    ---- the counter menu -------------------------------------------------------------------------------------------
    function api.counterUpdate(player, counter, option)
        local op = option % 8
        local laneA, laneB = math.floor(option / 8) % 16, math.floor(option / 128) % 16
        local quills = math.floor(option / 2048) % 4096
        local race, raceNo = selling(counter.color)
        if not race then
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
            local result, extra = api.buy(player, counter, laneA, laneB, quills)
            player:updateEvent(extra or result, quills, quills * M.QUILL_PRICE, 0, 0, 0, weather, counter.color)
        end
    end

    function api.counterTrigger(player, counter)
        pcall(api.recover, player)
        local race, raceNo = selling(counter.color)
        if not race then player:startEvent(counter.closed); return end
        player:startEvent(counter.menu, race.displayId, math.floor(player:getXPos() * 1000), math.floor(player:getZPos() * 1000),
            math.floor(player:getYPos() * 1000), player:getRotPos() * 16, 0, field(raceNo).weather, counter.color)
    end

    return api
end

return M
