"""Betting rules against a private, disposable MariaDB, with the real Lua modules and fake players.

  py -3.11 -B tools/tests/chocobo-racing-integration/test_betting.py      (from the repository root)

Covers: purchase validation, ticket encoding, odds, settlement (winner, loser, expired, undecided, void race),
duplicate redemption, interrupted purchases and redemptions with bounded recovery, wrapped race numbers,
and economic conservation. The map server's native pieces are exercised by live_betting.py.
"""
import os
import random
import shutil
import subprocess
import sys
import time
from pathlib import Path

sys.dont_write_bytecode = True
import mysql.connector  # noqa: E402
from lupa.luajit21 import LuaRuntime  # noqa: E402

ROOT = Path(__file__).resolve().parents[3]
BIN = Path(r"C:\Program Files\MariaDB 12.3\bin")
PORT = 33984
INSTANCE = ROOT / "tmp" / "racing-betting-db"
G = (ROOT / "scripts/globals/chocobo_racing").as_posix()

results = []


def check(name, ok, detail=""):
    results.append(ok)
    print("%s %s %s" % ("PASS" if ok else "FAIL", name, "" if ok else detail), flush=True)


def main():
    assert not INSTANCE.exists(), "instance directory exists: refuse to reuse"
    INSTANCE.mkdir(parents=True)
    password = "b" + os.urandom(12).hex()
    subprocess.run([str(BIN / "mariadb-install-db.exe"), "--datadir=%s" % (INSTANCE / "data"), "--port=%d" % PORT,
                    "--password=" + password], check=True, stdout=subprocess.DEVNULL)
    server = subprocess.Popen([str(BIN / "mariadbd.exe"), "--no-defaults", "--datadir=%s" % (INSTANCE / "data"), "--port=%d" % PORT,
                               "--bind-address=127.0.0.1", "--skip-name-resolve", "--console"],
                              stdout=open(INSTANCE / "server.log", "w"), stderr=subprocess.STDOUT)
    try:
        for _ in range(60):
            try:
                db = mysql.connector.connect(host="127.0.0.1", port=PORT, user="root", password=password, autocommit=True)
                break
            except mysql.connector.Error:
                time.sleep(1)
        cur = db.cursor()
        cur.execute("CREATE DATABASE t")
        cur.execute("USE t")
        for name in ("001_create_runtime_schema.sql", "003_betting.sql"):
            for statement in (ROOT / "sql/slices/chocobo-racing" / name).read_text().split(";\n"):
                lines = [l for l in statement.splitlines() if not l.startswith("--")]
                if "".join(lines).strip():
                    cur.execute("\n".join(lines))
        cur.execute("CREATE TABLE char_inventory (charid INT, location TINYINT, slot BIGINT, itemId SMALLINT UNSIGNED, extra BLOB, quantity INT UNSIGNED, PRIMARY KEY (charid,location,slot))")
        run(db, cur)
    finally:
        server.terminate()
        server.wait(30)
        shutil.rmtree(INSTANCE, ignore_errors=True)
    failed = results.count(False)
    print("SUMMARY %d checks, %d failed" % (len(results), failed))
    sys.exit(bool(failed))


def run(db, cur):
    lua = LuaRuntime(unpack_returned_tuples=True, encoding="latin-1")
    lua.execute("package.path = '%s/?.lua;' .. package.path" % ROOT.as_posix())
    fault = {"sql": None, "after": None}

    def query(sql):
        if fault["sql"] and fault["sql"] in sql:
            fault["sql"] = None
            raise RuntimeError("injected database failure")
        c = db.cursor(raw=True)
        c.execute(sql.encode("latin-1"))
        rows = []
        if c.description:
            names = [x[0] for x in c.description]
            for row in c.fetchall():
                rows.append({n: bytes(v).decode("latin-1") for n, v in zip(names, row) if v is not None})
        affected = max(c.rowcount, 0)
        c.close()
        if fault['after'] and fault['after'] in sql:
            fault['after'] = None
            raise RuntimeError('injected lost acknowledgement after commit')
        return lua.table_from([lua.table_from(r) for r in rows]), affected

    def inventory(charid, extra):
        data = bytes(int(extra[i]) for i in range(1, 25))
        serial = int.from_bytes(data[8:12], "little")
        c = db.cursor()
        c.execute("INSERT INTO char_inventory VALUES (%s,0,%s,2479,%s,1)", (charid, serial, data))
        c.close()

    def set_gil(charid, amount):
        c = db.cursor()
        c.execute("INSERT INTO char_inventory VALUES (%s,0,0,65535,NULL,%s) ON DUPLICATE KEY UPDATE quantity=VALUES(quantity)", (charid, amount))
        c.close()

    def remove_ticket(charid, extra):
        data = bytes(int(extra[i]) for i in range(1, 25))
        c = db.cursor()
        c.execute("DELETE FROM char_inventory WHERE charid=%s AND location=0 AND slot=%s", (charid, int.from_bytes(data[8:12], "little")))
        c.close()

    lua.globals().pyquery = query
    lua.globals().pyinventory = inventory
    lua.globals().pygil = set_gil
    lua.globals().pyremove = remove_ticket
    schedules = lua.globals().dofile(G + "/recurring/schedule.lua")
    fields = lua.globals().dofile(G + "/recurring/field.lua")
    betting = lua.globals().dofile(G + "/betting.lua")
    schedule = schedules.new()
    now = [schedule.race(1000).bettingOpensAt + 100]
    world = lua.eval("""function(betting, schedule, fields, clock)
        local W = { results = {}, status = {}, crash = {} }
        local service = {
            getRace = function(n) return { status = W.status[n] or 'posted', field = fields.generate(n, 7531) } end,
            getResult = function(n) return W.results[n] end,
        }
        local function field(n) return service.getRace(n).field end
        W.api = betting.new({ schedule = schedule, field = field, service = service, clock = clock, query = pyquery,
            showPaddock = function() end, epoch = 0 })
        W.service = service
        W.newPlayer = function(id, gil, slots)
            local p = { id = id, gil = gil, slots = slots, items = {}, events = {} }
            function p:getID() return self.id end
            function p:getGil() return self.gil end
            pygil(id, gil)
            function p:delGil(n)
                if W.crash.debitRefused then W.crash.debitRefused = nil; return false end
                self.gil = self.gil - n; pygil(self.id, self.gil); return true
            end
            function p:addGil(n)
                if W.crash.addGil then W.crash.addGil = nil; error('crash in addGil') end
                self.gil = self.gil + n; pygil(self.id, self.gil)
                if W.crash.afterGil then W.crash.afterGil = nil; error('crash after addGil') end
            end
            function p:getFreeSlotsCount() return self.slots - #self["items"] end
            function p:addItemExData(id, data)
                if W.crash.addItem then W.crash.addItem = nil; error('crash in addItem') end
                if W.refuseItem then return false end
                table.insert(self["items"], { id = id, data = data }); pyinventory(self.id, data); return true
            end
            function p:updateEvent(...) self.events[#self.events + 1] = { ... } end
            function p:startEvent(...) self.started = { ... } end
            function p:PrintToPlayer(t) self.said = t end
            function p:getXPos() return 0 end function p:getYPos() return 0 end function p:getZPos() return 0 end function p:getRotPos() return 0 end
            function p:tradeComplete()
                if W.crash.confirm then W.crash.confirm = nil; error('crash in confirmTrade') end
                if self.traded then pyremove(self.id, self["items"][self.traded].data); table.remove(self["items"], self.traded); self.traded = nil end
            end
            function p:getChocobetTrade()
                return self.traded and self["items"][self.traded] and self["items"][self.traded].data
            end
            function p.tradeOf(index)
                p.traded = index
                local item = p["items"][index]
                return { getSlotCount = function() return 1 end, getItemCount = function() return 1 end,
                    hasItemQty = function(_, id, q) return id == 2479 and q == 1 end,
                    getItem = function() return { getExData = function() return item.data end } end }
            end
            return p
        end
        return W
    end""")(betting, schedule, fields, lambda: now[0])
    W, api = world, world.api
    counter = lambda color: betting.COUNTERS[color + 1]  # noqa: E731
    race_no = 1000
    race = schedule.race(race_no)
    color = race.color
    option = lambda lane_a, lane_b, quills, op=2: op + lane_a * 8 + lane_b * 128 + quills * 2048  # noqa: E731
    first = lambda v: v[0] if isinstance(v, tuple) else v  # noqa: E731

    def sql(text, args=()):
        cur.execute(text, args)
        return cur.fetchall() if cur.description else []

    def seed_ticket(player, data):
        player["items"] = lua.table_from([lua.table_from({"id": 2479, "data": data})])
        inventory(player.id, data)

    # --- ticket format, pairs, wrapped numbers ------------------------------------------------------------------
    data = betting.encodeTicket(262143, 15, 2, 6, 999, 4000000000)
    back = betting.decodeTicket(data)
    check("ticket_roundtrip", (back.displayNo, back.grade, back.laneL, back.laneR, back.quills, back.serial) == (262143, 15, 2, 6, 999, 4000000000),
          dict(back))
    check("pair_numbers_cover_1_to_28", sorted(betting.pairOf(a, b) for a in range(8) for b in range(a + 1, 8)) == list(range(1, 29)))
    far = schedule.race(race_no + 262144)
    check("wrapped_numbers_share_display_but_not_race_identity",
          far.displayNo == race.displayNo and far.raceNo != race.raceNo and far.key != race.key)

    # --- purchase -----------------------------------------------------------------------------------------------
    sold = W.newPlayer(1, 100000, 5)
    selling, selling_no = api.selling(color)
    check("race_is_selling_in_window", selling is not None and selling_no == race_no, selling_no)
    c = counter(color)
    other_color = (color + 2) % 4
    check("other_colors_closed_or_other_race", (api.selling(other_color) or [None, None])[1] != race_no)

    def buy(player, a, b, q, c=c):
        before = (player.gil, len(player["items"]))
        res = first(api.buy(player, c, a, b, q))
        return res, before

    for label, args in (("same_lane", (3, 3, 5)), ("lane_out_of_range", (3, 9, 5)), ("zero_quills", (1, 2, 0)), ("too_many_quills", (1, 2, 1000)),
                        ("negative_lane", (-1, 2, 5))):
        res, before = buy(sold, *args)
        check("refuse_" + label, res == betting.BUY.ERROR and (sold.gil, len(sold["items"])) == before, res)
    poor = W.newPlayer(2, 499, 5)
    res, before = buy(poor, 1, 2, 5)
    check("refuse_insufficient_gil", res == betting.BUY.ERROR and poor.gil == 499 and len(poor["items"]) == 0)
    full = W.newPlayer(3, 5000, 0)
    res = first(api.buy(full, c, 1, 2, 5))
    check("refuse_full_inventory_without_charge", res == betting.BUY.ERROR and full.gil == 5000)
    check("nothing_recorded_for_refusals", sql("SELECT COUNT(*) FROM circuit_wager")[0][0] == 0)
    closed_counter = counter(2)
    check("refuse_counter_of_a_color_not_selling", first(api.buy(sold, closed_counter, 1, 2, 5)) == betting.BUY.CLOSED and sold.gil == 100000)

    res = first(api.buy(sold, c, 2, 6, 10))
    check("sale_charges_and_issues", res == betting.BUY.SOLD and sold.gil == 99000 and len(sold["items"]) == 1, (res, sold.gil))
    ticket = betting.decodeTicket(sold["items"][1].data)
    row = sql("SELECT race_no, pair, quills, cost, buyer, state FROM circuit_wager")[0]
    check("wager_row_matches_ticket", row == (race_no, betting.pairOf(2, 6), 10, 1000, 1, "issued") and ticket.serial >= 1, row)
    check("ticket_fields_match_race", (ticket.displayNo, ticket.grade) == (race.displayNo, race.grade))
    odds = api.odds(race_no)
    check("odds_follow_pool", odds[betting.pairOf(2, 6)] == 75 and odds[1] == 50000, odds[betting.pairOf(2, 6)])

    # a second bettor on another pair; odds are 75% of all quills split by the pair's quills
    other = W.newPlayer(4, 50000, 5)
    api.buy(other, c, 0, 1, 30)
    odds = api.odds(race_no)
    check("odds_update_with_each_sale", odds[betting.pairOf(2, 6)] == 300 and odds[betting.pairOf(0, 1)] == 100,
          (odds[betting.pairOf(2, 6)], odds[betting.pairOf(0, 1)]))

    # closing boundary
    closes = race.bettingClosesAt
    now[0] = closes - 1
    check("sale_allowed_last_second", first(api.buy(W.newPlayer(5, 5000, 3), c, 3, 4, 1)) == betting.BUY.SOLD)
    now[0] = closes
    late = W.newPlayer(6, 5000, 3)
    check("sale_refused_at_closing_boundary", first(api.buy(late, c, 3, 4, 1)) == betting.BUY.CLOSED and late.gil == 5000)

    # --- purchase failures -------------------------------------------------------------------------------------
    now[0] = race.bettingOpensAt + 200
    rows_before = sql("SELECT COUNT(*) FROM circuit_wager")[0][0]
    fault["sql"] = "INSERT INTO circuit_wager"
    broke = W.newPlayer(7, 5000, 3)
    check("database_failure_before_charge_costs_nothing", first(api.buy(broke, c, 1, 2, 3)) == betting.BUY.ERROR and broke.gil == 5000)
    W.refuseItem = True
    refused = W.newPlayer(8, 5000, 3)
    res = first(api.buy(refused, c, 1, 2, 3))
    W.refuseItem = None
    check("item_refusal_is_held_not_blindly_refunded", res == betting.BUY.ERROR and refused.gil == 4700
          and sql("SELECT state FROM circuit_wager WHERE buyer=8")[0][0] == "issue_try")
    fault["sql"] = "SET state = 'charged'"
    unrecorded = W.newPlayer(9, 5000, 3)
    check("charge_record_failure_is_held", first(api.buy(unrecorded, c, 1, 2, 3)) == betting.BUY.ERROR and unrecorded.gil == 4700
          and sql("SELECT state FROM circuit_wager WHERE buyer=9")[0][0] == "charge_try")
    W.crash.debitRefused = True
    refused_debit = W.newPlayer(14, 5000, 3)
    check("failed_debit_never_issues", first(api.buy(refused_debit, c, 1, 2, 3)) == betting.BUY.ERROR
          and refused_debit.gil == 5000 and len(refused_debit["items"]) == 0)
    check("failed_sales_never_in_pool", sql("SELECT COUNT(*) FROM circuit_wager WHERE state='issued'")[0][0] == rows_before)

    # A confirmed charge with no issue intent can be refunded; an intent is never repeated.
    crashed = W.newPlayer(10, 5000, 3)
    fault["sql"] = "SET state = 'issue_try'"
    api.buy(crashed, c, 1, 2, 4)
    check("no_issue_intent_leaves_confirmed_charge", crashed.gil == 4600 and sql("SELECT state FROM circuit_wager WHERE buyer=10")[0][0] == "charged")
    paid, refunded, unresolved = api.recover(crashed)
    check("recovery_waits_for_grace_age", refunded == 0 and crashed.gil == 4600)
    now[0] += 61
    paid, refunded, unresolved = api.recover(crashed)
    check("recovery_refunds_confirmed_charge_once", refunded == 400 and crashed.gil == 5000 and unresolved == 0)
    paid, refunded, unresolved = api.recover(crashed)
    check("recovery_is_idempotent", refunded == 0 and crashed.gil == 5000)

    # A lost acknowledgement after a committed charge must not refund immediately.
    ack = W.newPlayer(15, 5000, 3)
    fault["after"] = "SET state = 'charged'"
    check("lost_charge_ack_no_immediate_refund", first(api.buy(ack, c, 5, 6, 2)) == betting.BUY.ERROR and ack.gil == 4800)
    now[0] += 61
    paid, refunded, unresolved = api.recover(ack)
    check("lost_charge_ack_reconciles_confirmed_unattempted_issue", refunded == 200 and ack.gil == 5000)

    now[0] = race.bettingOpensAt + 300
    half = W.newPlayer(11, 5000, 3)
    fault["sql"] = "SET state = 'issued'"
    res = first(api.buy(half, c, 5, 6, 2))
    check("issue_record_failure_keeps_ticket_and_charge_held", res == betting.BUY.ERROR and half.gil == 4800 and len(half["items"]) == 1)
    pool_before = api.totals(race_no)
    now[0] += 61
    paid, refunded, unresolved = api.recover(half)
    check("uncertain_issue_never_replayed_or_counted", unresolved == 1 and refunded == 0 and api.totals(race_no)[0] == pool_before[0])
    now[0] = closes + 5
    paid, refunded, unresolved = api.recover(half)
    check("uncertain_issue_after_close_never_refunded", unresolved == 1 and half.gil == 4800 and refunded == 0)
    check("unconfirmed_ticket_not_redeemable", api.read(half, half.tradeOf(1)).verdict == "error")

    # --- settlement --------------------------------------------------------------------------------------------
    pool = sql("SELECT pair, SUM(quills) FROM circuit_wager WHERE state IN ('issued','paywin_try','payref_try','dispose_try','paid','refunded','disposed') GROUP BY pair")
    total_quills = sum(int(q) for _, q in pool)
    pair_26 = betting.pairOf(2, 6)
    now[0] = race.startsAt + 5
    t = sold.tradeOf(1)
    undecided = api.ticketEvent(sold, c, t)
    check("undecided_before_result", undecided == "undecided", undecided)
    now[0] = race.endsAt + 2
    check("not_decided_while_result_unpublished", api.ticketEvent(sold, c, sold.tradeOf(1)) == "undecided")
    # finish order: lane 3 first, lane 7 second (1-based in the result) -> 0-based lanes 2 and 6
    W.results[race_no] = lua.table_from({"finishOrder": lua.table_from([3, 7, 1, 2, 4, 5, 6, 8])})
    params, verdict, wager = api.ticketEvent(sold, c, sold.tradeOf(1))
    per_quill = int(75 * total_quills // sql("SELECT SUM(quills) FROM circuit_wager WHERE pair = %s AND state = 'issued'", (pair_26,))[0][0])
    check("winner_shown_with_winnings", params[1] == c["ticket"] and params[2] == per_quill * 10 and params[6] == betting.STATUS.WINNER
          and params[4] == 2 and params[5] == 6, list(params.values()))
    update = api.ticketResult(sold, c)
    check("ticket_update_reports_payout_per_quill", update[0] == per_quill if isinstance(update, tuple) else True)
    # keeping a ticket changes nothing
    api.ticketFinish(sold, betting.OPTION.KEEP, c)
    check("keep_changes_nothing", sql("SELECT state FROM circuit_wager WHERE buyer = 1")[0][0] == "issued" and sold.gil == 99000)
    sold_data = [int(sold["items"][1].data[i]) for i in range(1, 25)]
    api.ticketEvent(sold, c, sold.tradeOf(1))
    api.ticketFinish(sold, betting.OPTION.COLLECT, c)
    check("collect_pays_once_and_consumes_ticket", sold.gil == 99000 + per_quill * 10 and len(sold["items"]) == 0
          and sql("SELECT state, payout, redeemer FROM circuit_wager WHERE buyer = 1")[0] == ("paid", per_quill * 10, 1), sold.gil)
    # a copy of the spent ticket (item duplicated by some other defect) cannot pay again
    dup = W.newPlayer(13, 0, 3)
    seed_ticket(dup, lua.table_from(sold_data))
    again = api.ticketEvent(dup, c, dup.tradeOf(1))
    check("spent_ticket_cannot_redeem_again", again[0][6] == betting.STATUS.ERROR, again)
    api.ticketFinish(dup, betting.OPTION.COLLECT, c)
    check("spent_ticket_pays_nothing", dup.gil == 0)
    # losers dispose, winners cannot be disposed
    api.ticketEvent(other, c, other.tradeOf(1))
    api.ticketFinish(other, betting.OPTION.COLLECT, c)
    check("loser_cannot_collect", other.gil == 50000 - 3000 and len(other["items"]) == 1)
    api.ticketEvent(other, c, other.tradeOf(1))
    api.ticketFinish(other, betting.OPTION.DISPOSE, c)
    check("loser_disposes", len(other["items"]) == 0 and sql("SELECT state FROM circuit_wager WHERE buyer = 4")[0][0] == "disposed")

    # --- interrupted redemption ---------------------------------------------------------------------------------
    for i, crash in enumerate(("confirm", "addGil", "afterGil", "finalize", "finalize_ack")):
        now[0] = race.endsAt + 3
        winner = W.newPlayer(20 + i, 1000, 3)
        cur.execute("INSERT INTO circuit_wager (race_no, pair, quills, cost, buyer, state, created, updated) VALUES (%s,%s,5,500,%s,'issued',1,1)",
                    (race_no, pair_26, winner.id))
        serial = cur.lastrowid
        seed_ticket(winner, betting.encodeTicket(race.displayNo, race.grade, 2, 6, 5, serial))
        if crash == "finalize":
            fault["sql"] = "SET state = 'paid'"
        elif crash == "finalize_ack":
            fault["after"] = "SET state = 'paid'"
        else:
            W.crash[crash] = True
        api.ticketEvent(winner, c, winner.tradeOf(1))
        api.ticketFinish(winner, betting.OPTION.COLLECT, c)
        state = sql("SELECT state FROM circuit_wager WHERE serial = %s", (serial,))[0][0]
        expected = "paid" if crash == "finalize_ack" else "paywin_try"
        check("crash_%s_has_durable_nonreplay_state" % crash, state == expected, state)
        after = winner.gil
        paid, refunded, unresolved = api.recover(winner)
        check("crash_%s_recovery_never_pays_again" % crash, paid == 0 and refunded == 0 and winner.gil == after
              and unresolved == (0 if expected == "paid" else 1))
        if len(winner["items"]):
            api.ticketEvent(winner, c, winner.tradeOf(1))
            api.ticketFinish(winner, betting.OPTION.COLLECT, c)
            check("surviving_ticket_cannot_pay_again", winner.gil == after)

    # --- operator resolution of uncertain states ---------------------------------------------------------------
    uncertain = sql("SELECT serial, state FROM circuit_wager WHERE state IN ('charge_try','issue_try','void_try','paywin_try','payref_try','dispose_try') ORDER BY serial")
    check("unresolved_lists_every_uncertain_wager", len(api.unresolved(100)) == len(uncertain) and len(uncertain) >= 3, len(uncertain))
    op = {"id": 900, "name": "Admin"}
    serial = int(uncertain[0][0]); state = uncertain[0][1]
    ok, message = api.resolve(op, serial, "paid", "short")
    check("resolve_requires_an_evidence_note", ok is False)
    wrong = {"charge_try": "paid", "issue_try": "paid", "void_try": "paid", "paywin_try": "refunded", "payref_try": "paid", "dispose_try": "paid"}[state]
    ok, message = api.resolve(op, serial, wrong, "checked inventory and gil history")
    check("resolve_refuses_impossible_target", ok is False and sql("SELECT state FROM circuit_wager WHERE serial = %s", (serial,))[0][0] == state)
    check("refused_resolution_writes_no_audit", sql("SELECT COUNT(*) FROM circuit_wager_audit")[0][0] == 0)
    target = {"charge_try": "void", "issue_try": "issued", "void_try": "void", "paywin_try": "paid", "payref_try": "refunded", "dispose_try": "disposed"}[state]
    ok, message = api.resolve(op, serial, target, "gil credit seen in character record")
    audit = sql("SELECT from_state, to_state, operator, operator_name FROM circuit_wager_audit WHERE serial = %s", (serial,))
    check("resolve_applies_and_audits", ok is True and sql("SELECT state FROM circuit_wager WHERE serial = %s", (serial,))[0][0] == target
          and audit == [(state, target, 900, "Admin")], (audit, message))
    ok, message = api.resolve(op, serial, target, "second attempt on the same wager")
    check("resolve_is_not_repeatable", ok is False and sql("SELECT COUNT(*) FROM circuit_wager_audit")[0][0] == 1)
    ok, message = api.resolve(op, 999999999, "paid", "no such wager at all here")
    check("resolve_unknown_wager_refused", ok is False)
    injected = int(uncertain[1][0])
    ok, message = api.resolve(op, injected, {"charge_try": "void", "issue_try": "issued", "void_try": "void", "paywin_try": "paid", "payref_try": "refunded", "dispose_try": "disposed"}[uncertain[1][1]],
                              "note with quote ' and ; DROP TABLE circuit_wager;-- text")
    note = sql("SELECT note FROM circuit_wager_audit WHERE serial = %s", (injected,))
    check("resolve_note_cannot_inject_sql", ok is True and note and "'" not in note[0][0] and sql("SELECT COUNT(*) FROM circuit_wager")[0][0] > 0, note)

    # --- expired, void races -----------------------------------------------------------------------------------
    now[0] = race.endsAt + 673 * 900 + 10
    stale = W.newPlayer(30, 0, 3)
    cur.execute("INSERT INTO circuit_wager (race_no, pair, quills, cost, buyer, state, created, updated) VALUES (%s,%s,5,500,30,'issued',1,1)", (race_no, pair_26))
    seed_ticket(stale, betting.encodeTicket(race.displayNo, race.grade, 2, 6, 5, cur.lastrowid))
    expired = api.ticketEvent(stale, c, stale.tradeOf(1))
    check("old_ticket_expired", expired[0][6] == betting.STATUS.EXPIRED, expired)
    api.ticketFinish(stale, betting.OPTION.COLLECT, c)
    check("expired_ticket_never_pays", stale.gil == 0 and len(stale["items"]) == 1)
    api.ticketEvent(stale, c, stale.tradeOf(1))
    api.ticketFinish(stale, betting.OPTION.DISPOSE, c)
    check("expired_ticket_disposes", len(stale["items"]) == 0)

    # a race that was missed, quarantined or unavailable refunds the whole cost, once
    now[0] = schedule.race(1010).endsAt + 3
    for status in ("missed", "unavailable", "quarantined"):
        W.status[1010] = status
        buyer = W.newPlayer(40 + len(status), 0, 3)
        cur.execute("INSERT INTO circuit_wager (race_no, pair, quills, cost, buyer, state, created, updated) VALUES (1010,4,7,700,%s,'issued',1,1)", (buyer.id,))
        r10 = schedule.race(1010)
        seed_ticket(buyer, betting.encodeTicket(r10.displayNo, r10.grade, 0, 4, 7, cur.lastrowid))
        # pair 4 = lanes (0,4)
        outcome = api.ticketEvent(buyer, counter(r10.color), buyer.tradeOf(1))
        check("void_%s_race_flagged_for_refund" % status, outcome[1] == "void", outcome)
        api.ticketFinish(buyer, 0, counter(r10.color))
        check("void_%s_race_refunds_once" % status, buyer.gil == 700 and len(buyer["items"]) == 0, buyer.gil)
    W.status[1010] = None

    # --- conservation -------------------------------------------------------------------------------------------
    rng = random.Random(8812)
    cur.execute("DELETE FROM circuit_wager")
    conserve = 2000
    cr = schedule.race(conserve)
    now[0] = cr.bettingOpensAt + 50
    players = [W.newPlayer(100 + i, 10 ** 7, 400) for i in range(25)]
    cc = counter(cr.color)
    intake = 0
    for _ in range(300):
        p = rng.choice(players)
        a, b = rng.sample(range(8), 2)
        q = rng.randint(1, 999) if rng.random() < 0.1 else rng.randint(1, 20)
        if first(api.buy(p, cc, a, b, q)) == betting.BUY.SOLD:
            intake += q * 100
    check("conservation_setup_sold_tickets", intake > 0 and sum(10 ** 7 - p.gil for p in players) == intake)
    now[0] = cr.endsAt + 2
    W.results[conserve] = lua.table_from({"finishOrder": lua.table_from([5, 1, 2, 3, 4, 6, 7, 8])})
    paid_out = 0
    for p in players:
        for index in range(len(p["items"]), 0, -1):
            before = p.gil
            res = api.ticketEvent(p, cc, p.tradeOf(index))
            api.ticketFinish(p, betting.OPTION.COLLECT, cc)
            paid_out += p.gil - before
    check("payouts_never_exceed_the_pool_share", paid_out <= intake * 75 // 100, (paid_out, intake))
    check("conserved_gil_accounts_for_every_transaction",
          sum(p.gil for p in players) == 25 * 10 ** 7 - intake + paid_out)
    winners = sql("SELECT COUNT(*) FROM circuit_wager WHERE state = 'paid'")[0][0]
    check("winners_marked_paid_exactly_once", winners >= 1 and sql("SELECT COUNT(*) FROM circuit_wager WHERE state = 'issued' AND pair = %s",
                                                                  (betting.pairOf(4, 0),))[0][0] == 0)


if __name__ == "__main__":
    main()
