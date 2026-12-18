"""Racing tote boards, entrant packets, announcements and queries on real DSConnect + DSGame with the XIHeadless
test client (disposable stack only).

  bash tools/tests/chocobo-racing-integration/stack.sh up <racing.conf>
  py -3 tools/tests/chocobo-raising/live_circuit.py <out_dir>      (from the repository root)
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
BOARD, ZONE, POS = 17064092, 70, "!pos -65.8 -14.5 -134 70"      # Jadamo, event 335
results = []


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


try:
    game = start_map(1)
    time.sleep(45)
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    # GM only to reach the circuit with !pos; gmlevel is read at login
    charid = q("SELECT c.charid FROM chars c JOIN accounts a ON a.id=c.accid WHERE a.login=%s", (ACCT[0],))[0][0]
    q("UPDATE chars SET gmlevel=5 WHERE charid=%s", (charid,))
    bot.close()
    time.sleep(100)                                                   # session cooldown before relogin
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    bot.gm(POS, settle=15)
    where = q("SELECT pos_zone FROM chars WHERE charid=%s", (charid,))[0][0]
    check("player_in_circuit", bot.tool("snapshot") and where == 70, where)

    clear()
    time.sleep(75)                                                    # two 30 s race slots
    heard = [raw(e) for e in packets()]
    texts = sorted({int.from_bytes(d[0x0A:0x0C], "little") & 0x7FFF for d in heard if d[0] == 0x36})
    specials = [d for d in heard if d[0] == 0x2A]
    check("announcements_text", {9183, 9288, 9290, 9291, 9292, 9293} <= set(texts), texts)
    named = [(u32(d, 0x08), int.from_bytes(d[0x1A:0x1C], "little") & 0x7FFF) for d in specials]
    check("announcements_race_name", named and all(9482 <= m <= 9512 or m == 9289 for _, m in named) and any(m == 9289 for _, m in named), named[:3])

    r, started = open_board()
    check("toteboard_event_opens", r.get("started") is True and started and int(json.dumps(r).count("335")) > 0, r)
    clear()
    bot.tool("event_update", option=3)
    time.sleep(2)
    update = [raw(e) for e in packets(0x5C)]
    check("toteboard_countdown", update and 0 <= u32(update[0], 4) <= 90 and u32(update[0], 4 + 7 * 4) <= 3,
          [u32(update[0], 4 + i * 4) for i in range(8)] if update else update)
    clear()
    bot.tool("event_update", option=8)
    time.sleep(2)
    paddock = [raw(e) for e in packets(0x5D)]
    check("toteboard_paddock_lane", len(paddock) >= 1, [p.hex()[:120] for p in paddock[:1]])

    odds = race_request(0, 1)
    check("odds_packet_all_no_bet", len(odds) == 1 and len(odds[0]) == 72
          and all(int.from_bytes(odds[0][16 + i * 2:18 + i * 2], "little") == 50000 for i in range(28)),
          [p.hex() for p in odds])
    listing = race_request(1, 2)
    modes = [int.from_bytes(p[16:18], "little") for p in listing]
    names = [listing[2][24 + i * 20:40 + i * 20].split(b"\0")[0].decode("latin-1") for i in range(8)] if modes == [1, 2, 3, 4] else []
    check("entrant_list_packets", modes == [1, 2, 3, 4] and all(len(p) == 180 for p in listing) and len(set(names)) == 8 and all(names),
          (modes, names))
    stored = [row[0] for row in q("SELECT payload FROM circuit_race")]
    check("entrant_names_match_a_stored_field", names and any(all(n.encode() in p for n in names) for p in stored), names[:2])
    check("bad_param_ignored", not race_request(4, 2) and not race_request(0, 3))
    close_event()

    board = chat("!chocorace")
    check("command_upcoming", "starts in" in board or "result in" in board, board[-300:])
    shown = chat("!chocorace results")
    check("command_results", "1st No." in shown, shown[-300:])
    number = int(board.split("Race ")[-1].split(" ")[0]) if "Race " in board else 0
    entrants = chat("!chocorace entrants %d" % number, 5)
    check("command_entrants", "STR " in entrants, entrants[-300:])
    check("no_bets_stored_or_tables_added", len(q("SHOW TABLES LIKE 'circuit%'")) == 6
          and q("SELECT COUNT(*) FROM circuit_wager")[0][0] == 0 and q("SELECT COUNT(*) FROM circuit_wager_audit")[0][0] == 0)

    # operator recovery through the real command (GM level 5 test character)
    q("INSERT INTO circuit_wager (race_no, pair, quills, cost, buyer, state, created, updated) VALUES (1, 1, 1, 100, %s, 'paywin_try', 1, 1)", (charid,))
    serial = q("SELECT serial FROM circuit_wager")[0][0]
    listed = chat("!chocorace unresolved", 5)
    check("command_unresolved_lists_the_wager", "paywin_try" in listed and ("#%d" % serial) in listed, listed[-200:])
    refused = chat("!chocorace resolve %d refunded checked the inventory and gil records" % serial, 5)
    check("command_resolve_refuses_impossible_state", q("SELECT state FROM circuit_wager")[0][0] == "paywin_try"
          and q("SELECT COUNT(*) FROM circuit_wager_audit")[0][0] == 0, refused[-200:])
    chat("!chocorace resolve %d paid checked the inventory and gil records" % serial, 5)
    check("command_resolve_applies_and_audits", q("SELECT state FROM circuit_wager")[0][0] == "paid"
          and q("SELECT from_state, to_state, operator FROM circuit_wager_audit") == [("paywin_try", "paid", charid)])
    q("DELETE FROM circuit_wager"); q("DELETE FROM circuit_wager_audit")

    # outside the circuit the request is ignored
    bot.gm("!pos 129 -5.35 -117 241", settle=15)
    check("request_ignored_outside_circuit", not race_request(0, 2))
    bot.gm(POS, settle=15)

    # racing disabled
    bot.close()
    game.kill()
    game.wait(30)
    open(conf, "w", encoding="utf8").write(full_conf.replace("chocobo_racing_enabled: 1", "chocobo_racing_enabled: 0"))
    before = states()
    game = start_map(2)
    time.sleep(100)                                                   # session cooldown before relogin
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    bot.gm(POS, settle=15)
    r, started = open_board()
    params = [u32(started[0], 8 + i * 4) for i in range(8)] if started else []
    check("disabled_board_shows_preparations", r.get("started") is True and 0xFFFFFFFF in params, (r, params))
    close_event()
    check("disabled_no_packets", not race_request(0, 1) and not race_request(0, 2))
    check("disabled_command_says_unavailable", "not available" in chat("!chocorace"))
    check("disabled_no_racing_writes", states() == before)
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
    for name in ("map1.log", "map2.log"):
        if os.path.exists(os.path.join(OUT, name)):
            errors += [ln for ln in open(os.path.join(OUT, name), errors="replace")
                       if ("racing" in ln.lower() or "choco" in ln.lower() or "olorinda" in ln or "Jadamo" in ln) and "[Error]" in ln]
    check("no_racing_lua_errors", not errors, errors[:2])
    failed = sum(not r["pass"] for r in results)
    json.dump({"results": results, "failed": failed}, open(os.path.join(OUT, "results.json"), "w"), indent=1)
    print("SUMMARY %d checks, %d failed" % (len(results), failed))
    sys.exit(bool(failed))
