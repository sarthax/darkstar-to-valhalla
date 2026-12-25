"""Betting counters, tickets, odds, redemption and recovery on real DSConnect + DSGame with the XIHeadless test client
(disposable stack only).

  bash tools/tests/chocobo-racing-integration/stack.sh up <racing.conf>
  py -3 -B tools/tests/chocobo-racing-integration/live_betting.py <out_dir>      (from the repository root)
  bash tools/tests/chocobo-racing-integration/stack.sh down
"""
import json
import os
import subprocess
import sys
import time

ROOT = os.getcwd()
H = os.path.join(ROOT, "tmp", "hl2")
RUN = os.path.join(H, "run")
OUT = os.path.abspath(sys.argv[1])
os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, os.path.join(H, "xibot", "tools"))
os.environ.update(XIBOT_MCP_DLL=os.path.join(H, "xibot", "out", "mcp", "XiHeadless.dll"), XI_PORT_AUTH="55331", XI_PORT_DATA="55330",
                  XI_PORT_VIEW="55101", XI_DSP_CREATE="1", XI_TELEMETRY_DIR=os.path.join(OUT, "telemetry"),
                  XIBOT_NAVMESH_DIR=os.path.join(OUT, "nonav"))
import mcp_client  # noqa: E402
import mysql.connector  # noqa: E402

mcp_client.OUT = OUT
from mcp_client import McpBot  # noqa: E402

db = mysql.connector.connect(host="127.0.0.1", port=33931, user="root", password=open(os.path.join(H, ".pw")).read().strip(),
                             database="dsph", autocommit=True)
ACCT = ("xhl01", "xhl01pw", "127.0.0.31")
FIRST_COUNTER = 17064070
COUNTER_POS = {0: "!pos -310 -4 -430.4 70", 1: "!pos -310.5 -4 -425.1 70", 2: "!pos -310.5 -4 -419.1 70", 3: "!pos -310 -4 -413.3 70"}
results = []
talks = []


def q(sql, args=()):
    k = db.cursor()
    k.execute(sql, args)
    r = k.fetchall() if k.description else []
    k.close()
    return r


def check(name, ok, detail=""):
    results.append({"check": name, "pass": bool(ok), "detail": str(detail)[:400]})
    print("%s %s %s" % ("PASS" if ok else "FAIL", name, str(detail)[:200]), flush=True)


bot = game = None
conf = os.path.join(RUN, "conf", "map_darkstar.conf")
full_conf = open(conf, encoding="utf8").read()


def start_map(number):
    log = open(os.path.join(OUT, "map%d.log" % number), "w")
    return subprocess.Popen([os.path.join(RUN, "DSGame-server_64.exe"), "--ip", "127.0.0.1", "--port", "56335"], cwd=RUN,
                            stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT)


def packets(opcode=None):
    entries = bot.tool("event_trace", max=256)
    return [e for e in entries if e["dir" if "dir" in e else "Dir"] == "in" and (opcode is None or int(e["opcode"], 16) == opcode)]


def raw(entry):
    return bytes.fromhex(entry.get("hex") or entry["Hex"])


def clear():
    bot.tool("event_trace", clear=True)


def race_request(param, kind):
    clear()
    bot.tool("raw_send", id=0x9B, hex=(param.to_bytes(4, "little") + kind.to_bytes(4, "little")).hex())
    time.sleep(3)
    return [raw(e) for e in packets(0x73 if kind == 1 else 0x74)]


def open_board():
    clear()
    r = bot.tool("talk_to_npc", npcId=BOARD)
    time.sleep(3)
    return r, [raw(e) for e in packets() if int(e["opcode"], 16) in (0x32, 0x34)]


def close_event():
    bot.tool("event_select", selection=0)
    time.sleep(3)


def u32(data, at):
    return int.from_bytes(data[at:at + 4], "little")


def chat(command, wait=3):
    bot.gm(command, settle=wait)
    return json.dumps(bot.tool("recent_chat"))


def states():
    return dict(q("SELECT number, status FROM circuit_race"))



def inv_gil():
    return int((q("SELECT quantity FROM char_inventory WHERE charid=%s AND itemId=65535", (charid,)) or [(0,)])[0][0])


def tickets():
    return [(s, bytes(e)) for s, e in q("SELECT slot, extra FROM char_inventory WHERE charid=%s AND itemId=2479 ORDER BY slot", (charid,))]


def serial_of(extra):
    return int.from_bytes(extra[8:12], "little")


def wagers(where=""):
    return q("SELECT serial, race_no, pair, quills, cost, buyer, state, payout FROM circuit_wager " + where + " ORDER BY serial")


def replies():
    return [raw(e) for e in packets(0x5C)]


def talk(color):
    bot.gm(COUNTER_POS[color], settle=12 if q("SELECT pos_zone FROM chars WHERE charid=%s", (charid,))[0][0] != 70 else 4)
    clear()
    r = bot.tool("talk_to_npc", npcId=FIRST_COUNTER + color)
    time.sleep(3)
    talks.append(r)
    return r


def pair_of(a, b):
    low, high = min(a, b), max(a, b)
    return low * (15 - low) // 2 + high - low


def buy(a, b, quills):
    clear()
    bot.tool("event_update", option=2 + a * 8 + b * 128 + quills * 2048)
    time.sleep(1.2)
    got = replies()
    return u32(got[-1], 4) if got else None


def settle(race_status="completed"):
    """Wait until the newest completed race is in the database."""
    for _ in range(120):
        done = q("SELECT number FROM circuit_race WHERE status='completed' ORDER BY number DESC LIMIT 1")
        if done:
            return done[0][0]
        time.sleep(1)


try:
    game = start_map(1)
    time.sleep(45)
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    charid = q("SELECT c.charid FROM chars c JOIN accounts a ON a.id=c.accid WHERE a.login=%s", (ACCT[0],))[0][0]
    q("UPDATE chars SET gmlevel=5 WHERE charid=%s", (charid,))
    q("UPDATE char_storage SET inventory=80 WHERE charid=%s", (charid,))     # room for 28 tickets
    bot.close()
    time.sleep(100)
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    bot.gm("!givegil 200000", settle=3)
    start_gil = inv_gil()
    check("test_character_has_gil", start_gil >= 200000, start_gil)

    # find a counter whose color has at least 15 s of betting left, then do all the purchases inside ONE event:
    # the test client ends an event by itself about 2 s after the first reply
    def burst(options, event_id):
        clear()
        for o in options:
            body = bytearray(16)
            body[4:8] = o.to_bytes(4, "little")
            body[10:12] = (1).to_bytes(2, "little")
            body[14:16] = event_id.to_bytes(2, "little")
            bot.tool("raw_send", id=0x5B, hex=bytes(body).hex())
            time.sleep(0.03)
        time.sleep(4)
        return [[u32(r, 4 + i * 4) for i in range(8)] for r in replies()]

    options = [1 + 0 * 8 + 1 * 128]                                                   # quote pair 1-2
    refused_options = [2 + 3 * 8 + 3 * 128 + 1 * 2048, 2 + 3 * 8 + 9 * 128 + 1 * 2048, 2 + 1 * 8 + 2 * 128, 2 + 1 * 8 + 2 * 128 + 1000 * 2048]
    buys = []
    for a in range(8):
        for b in range(a + 1, 8):
            buys.append((pair_of(a, b), 2 + a * 8 + b * 128 + 1 * 2048))
    color = menu = None
    seen_events = []
    answers = []
    gil_before = inv_gil()
    for _ in range(15):                                # a closed or closing counter charges nothing, so just try the next one
        for c in range(4):
            r = talk(c)
            seen_events.append(r.get("eventId"))
            if r.get("started") and r.get("eventId") in (212, 213, 214, 215):
                answers = burst(options + refused_options + [o for _, o in buys], r["eventId"])
                if len(answers) == 33 and [a[0] for a in answers[5:]] == [1] * 28:
                    color, menu = c, r["eventId"]
                    break
                gil_before = inv_gil()
                time.sleep(2)
            elif r.get("started"):
                time.sleep(1)
        if color is not None:
            break
    check("an_open_counter_found", color is not None, (seen_events, [a[0] for a in answers[5:]]))
    check("closed_counters_show_the_closed_event", any(e in (217, 218, 219, 220) for e in seen_events), seen_events)
    check("one_reply_per_request", len(answers) == 1 + 4 + 28, len(answers))
    quote = answers[0] if answers else [0] * 8
    check("pair_pick_quotes_no_bet_odds", quote[2] == 50000 and quote[1] == 1, quote)
    check("invalid_purchases_refused", [a[0] for a in answers[1:5]] == [3, 3, 3, 3], [a[0] for a in answers[1:5]])
    sold = [a[0] for a in answers[5:]]
    check("all_28_pairs_sold", sold == [1] * 28, sold)
    check("exactly_cost_charged", gil_before - inv_gil() == 2800, gil_before - inv_gil())
    rows = wagers("WHERE state='issued'")
    got = tickets()
    check("rows_and_tickets_match", len(rows) == 28 and len(got) == 28 and {r[0] for r in rows} == {serial_of(e) for _, e in got},
          (len(rows), len(got)))
    one = got[0][1]
    head = int.from_bytes(one[0:4], "little")
    row = [r for r in rows if r[0] == serial_of(one)][0]
    check("ticket_race_identity_is_authoritative",
          row[1] % 262144 == head & 0x3FFFF and (head >> 18) & 63 in range(11, 16), (row[1], head & 0x3FFFF, (head >> 18) & 63))
    lanes = ((head >> 24) & 15, (head >> 28) & 15)
    check("ticket_pair_matches_row", row[2] == pair_of(*lanes) and int.from_bytes(one[4:6], "little") & 1023 == row[3] == 1, (lanes, row))

    # odds on the tote board's own packet reflect the pool: 28 pairs of one quill each, 75% of 28 quills back per quill
    race_no = rows[0][1]
    odds = race_request(color, 1)
    values = [int.from_bytes(odds[0][16 + i * 2:18 + i * 2], "little") for i in range(28)] if odds else []
    check("odds_packet_shows_the_pool", values and set(values) == {2100}, values[:6])
    # the counter must stop selling this color after the close
    r = {}
    for _ in range(40):
        r = talk(color)
        if r.get("eventId") in (217, 218, 219, 220):
            break
        bot.tool("event_select", selection=0)
        time.sleep(4)
    check("counter_stops_selling_this_color_after_close", r.get("eventId") in (217, 218, 219, 220), r)
    bot.tool("event_select", selection=0)
    time.sleep(2)

    # wait for the result, then redeem every ticket
    for _ in range(150):
        if q("SELECT status FROM circuit_race WHERE number=%s", (race_no,))[0][0] == "completed":
            break
        time.sleep(2)
    done = q("SELECT status FROM circuit_race WHERE number=%s", (race_no,))[0][0]
    check("race_completed", done == "completed", done)
    shown = chat("!chocorace results")
    import re
    shown_no = race_no % 262144
    m = [(int(x), int(y)) for n, x, y in re.findall(r"Race (\d+): 1st No\.(\d+) [^,]*, 2nd No\.(\d+)", shown) if int(n) == shown_no]
    check("result_visible_after_completion", len(m) == 1, shown[-300:])
    win = pair_of(m[0][0] - 1, m[0][1] - 1) if m else None
    paid = 0
    outcomes = []
    for index in range(40):
        left = tickets()
        if not left:
            break
        slot, extra = left[0]
        row = [r for r in wagers() if r[0] == serial_of(extra)][0]
        gil0 = inv_gil()
        clear()
        t = bot.tool("trade_npc", npcId=FIRST_COUNTER + color, items=[{"itemId": 2479, "qty": 1}])
        time.sleep(3)
        winner = row[2] == win
        if index == 0:                                                   # the client asks for the result once
            bot.tool("event_update", option=0)
            time.sleep(3)
            ask = replies()
            check("ticket_update_reports_result", bool(ask) and ((u32(ask[-1], 4) == 2100) == winner or u32(ask[-1], 4 + 7 * 4) == 1) , [u32(ask[-1], 4 + i * 4) for i in range(8)] if ask else ask)
            if tickets() and len(tickets()) == len(left):
                bot.tool("trade_npc", npcId=FIRST_COUNTER + color, items=[{"itemId": 2479, "qty": 1}])
                time.sleep(3)
        bot.tool("event_select", selection=1 if winner else 3)
        time.sleep(3)
        outcomes.append((row[2], winner, inv_gil() - gil0, wagers("WHERE serial=%s" % row[0])[0][6], t))
        paid += inv_gil() - gil0
    states_now = [r[6] for r in wagers()]
    check("every_ticket_redeemed_or_disposed", not tickets() and len(states_now) == 28, (len(tickets()), states_now.count("issued")))
    win_rows = [o for o in outcomes if o[1]]
    check("exactly_one_winner_paid", len(win_rows) == 1 and win_rows[0][2] == 2100 and states_now.count("paid") == 1, (win_rows, states_now.count("paid")))
    check("losers_disposed", states_now.count("disposed") == 27, states_now.count("disposed"))
    check("economic_conservation", paid == 2100 and 2800 - paid == 700, paid)
    final = {r[6] for r in wagers()}
    check("no_wager_left_open", final <= {"paid", "disposed"}, final)
    bot.close()
    game.kill()
    game.wait(30)

    # Recovery across a restart: a confirmed charge with no issue intent may be
    # refunded; a payout attempt is held because its effect is ambiguous.
    time.sleep(100)
    q("DELETE FROM circuit_wager")
    game = start_map(2)
    time.sleep(45)
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    q("INSERT INTO circuit_wager (race_no,pair,quills,cost,buyer,state,payout,redeemer,created,updated) VALUES (1,1,5,500,%s,'paywin_try',1234,%s,1,1)", (charid, charid))
    q("INSERT INTO circuit_wager (race_no,pair,quills,cost,buyer,state,created,updated) VALUES (1,1,5,500,%s,'charged',1,1)", (charid,))
    g0 = inv_gil()
    chat("!chocorace recover")
    check("confirmed_charge_refunded_uncertain_payout_held", inv_gil() - g0 == 500 and [r[6] for r in wagers()] == ["paywin_try", "void"], (inv_gil() - g0, wagers()))
    chat("!chocorace recover")
    check("recover_is_repeat_safe", inv_gil() - g0 == 500, inv_gil() - g0)
    bot.close()
    game.kill()
    game.wait(30)

    # betting table missing: counters stay closed, map server keeps running
    q("DROP TABLE circuit_wager")
    time.sleep(100)
    game = start_map(3)
    time.sleep(45)
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    r = talk(0)
    check("without_betting_table_counter_is_closed", r.get("started") and r.get("eventId") in (217, 218, 219, 220), r)
    bot.tool("event_select", selection=0)
    log3 = open(os.path.join(OUT, "map3.log"), errors="replace").read()
    check("without_betting_table_server_says_so", "betting schema v2 or InnoDB admission failed" in log3 and game.poll() is None)
except Exception as e:
    import traceback
    traceback.print_exc()
    check("run_completed", False, repr(e))
finally:
    if bot:
        try:
            bot.close()
        except Exception:
            pass
    if game:
        game.kill()
        game.wait(30)
    errors = []
    for name in ("map1.log", "map2.log", "map3.log"):
        if os.path.exists(os.path.join(OUT, name)):
            errors += [ln for ln in open(os.path.join(OUT, name), errors="replace")
                       if ("racing" in ln.lower() or "choco" in ln.lower() or "betting" in ln.lower()) and ("[Error]" in ln or "failed" in ln.lower())
                       and not (name == "map3.log" and "counters stay closed" in ln)]  # the induced refusal, asserted above
    check("no_racing_lua_errors", not errors, errors[:2])
    failed = sum(not r["pass"] for r in results)
    json.dump({"results": results, "failed": failed}, open(os.path.join(OUT, "results.json"), "w"), indent=1)
    print("SUMMARY %d checks, %d failed" % (len(results), failed))
    sys.exit(bool(failed))
