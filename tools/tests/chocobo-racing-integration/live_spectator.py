"""Recurring-race spectator playback on real DSConnect + DSGame with the headless client (disposable stack only).

  bash tools/tests/chocobo-racing-integration/stack.sh up <racing.conf with chocobo_racing_spectator: 1>
  py -3 -B tools/tests/chocobo-racing-integration/live_spectator.py <out_dir>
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

results = []
talks = []


def q(sql, args=()):
    k = db.cursor()
    k.execute(sql, args or None)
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




def raw(entry):
    return bytes.fromhex(entry.get("hex") or entry["Hex"])


def clear():
    bot.tool("event_trace", clear=True)


def u32(data, at):
    return int.from_bytes(data[at:at + 4], "little")


conf = os.path.join(RUN, "conf", "map_darkstar.conf")


def start_map(number):
    log = open(os.path.join(OUT, "map%d.log" % number), "w")
    return subprocess.Popen([os.path.join(RUN, "DSGame-server_64.exe"), "--ip", "127.0.0.1", "--port", "56335"], cwd=RUN,
                            stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT)


GRAND = "!pos -65 -14.5 -120 70"
OUTSIDE = "!pos -311 -4 -430.4 70"


def seen(*opcodes):
    return [(int(e["opcode"], 16), raw(e)) for e in bot.tool("event_trace", max=512)
            if e["dir" if "dir" in e else "Dir"] == "in" and int(e["opcode"], 16) in opcodes]


def wait_for(opcode, seconds):
    for _ in range(seconds * 2):
        got = [d for op, d in seen(opcode) if op == opcode]
        if got:
            return got
        time.sleep(0.5)
    return []


def burst(options):
    for o in options:
        body = bytearray(16)
        body[4:8] = o.to_bytes(4, "little")
        body[10:12] = (1).to_bytes(2, "little")
        body[14:16] = (210).to_bytes(2, "little")
        bot.tool("raw_send", id=0x5B, hex=bytes(body).hex())
        time.sleep(0.05)
    time.sleep(3)


try:
    game = start_map(1)
    time.sleep(45)
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    charid = q("SELECT c.charid FROM chars c JOIN accounts a ON a.id=c.accid WHERE a.login=%s", (ACCT[0],))[0][0]
    q("UPDATE chars SET gmlevel=5 WHERE charid=%s", (charid,))
    bot.close()
    time.sleep(100)
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)

    # outside the grandstand: no session starts for the race, only the zone calls
    bot.gm(OUTSIDE, settle=15)
    clear()
    time.sleep(65)
    check("no_session_outside_the_grandstand", not [1 for op, d in seen(0x34) if int.from_bytes(d[0x2C:0x2E], "little") == 210])

    # in the grandstand: the next race start begins a session
    bot.gm(GRAND, settle=10)
    clear()
    starts = wait_for(0x34, 80)
    frames = [d for op, d in seen(0x69)]
    check("session_starts_at_race_start", len(starts) >= 1 and int.from_bytes(starts[0][0x2C:0x2E], "little") == 210
          and int.from_bytes(starts[0][0x2E:0x30], "little") == 9, [s.hex()[:80] for s in starts[:1]])
    time.sleep(1)
    frames = [d for op, d in seen(0x69)]
    check("six_frames_follow", len(frames) == 6 and [d[4] for d in frames] == [1, 2, 3, 3, 4, 5], [d[4] for d in frames])
    display = int.from_bytes(starts[0][0x08:0x0C], "little") if starts else 0
    shown_no = display & 0x3FFFF
    grade = (display >> 18) & 63
    check("display_id_is_a_circuit_race", 11 <= grade <= 15, (display, grade))

    # callbacks: answered from the session's own data
    clear()
    burst([5, 274, 530, 17])
    got = seen(0x5C, 0x5D)
    replies = [d for op, d in got if op == 0x5C]
    strings = [d for op, d in got if op == 0x5D]
    check("replies_to_5_274_530_17", len(replies) == 4 and len(strings) == 2, [len(replies), len(strings)])
    result_word = u32(replies[0], 4 + 4 * 4) if replies else None
    frame4 = int.from_bytes(frames[4][8:12], "little") if len(frames) == 6 else None
    check("result_word_matches_frame", result_word == frame4 and all(u32(r, 4 + 4 * 4) == frame4 for r in replies), (result_word, frame4))
    names = [s[0x28 + i * 16: 0x28 + i * 16 + 15].split(b"\0")[0].decode("latin-1") for s in strings for i in range(4)] if len(strings) == 2 else []
    check("eight_names_in_two_halves", len([n for n in names if n]) == 8, names)
    # the session's race: wait for it to complete, find it, compare names, and check it is not the next race
    for _ in range(90):
        rows = q("SELECT number, payload FROM circuit_race WHERE status='completed' AND number % 262144 = %s", (shown_no,))
        if rows:
            break
        time.sleep(2)
    own = rows[0] if rows else None
    check("names_belong_to_the_session_race", own is not None and all(n.encode() in own[1] for n in names if n), names[:2])
    nxt = q("SELECT payload FROM circuit_race WHERE number = %s", (own[0] + 1,)) if own else []
    check("names_are_not_the_next_races", bool(nxt) and not all(n.encode() in nxt[0][0] for n in names if n))
    payout = u32(replies[3], 4 + 2 * 4) if len(replies) == 4 else None
    check("payout_is_zero_without_bets", payout == 0, payout)
    bot.tool("event_select", selection=0)
    time.sleep(3)

    # the next race starts its own session, bound to that race
    clear()
    starts = wait_for(0x34, 70)
    check("next_race_starts_another_session", len(starts) >= 1)
    second = int.from_bytes(starts[0][0x08:0x0C], "little") & 0x3FFFF if starts else 0
    check("consecutive_race_numbers", second == (shown_no + 1) % 262144, (shown_no, second))
    burst([274])
    later = [d for op, d in seen(0x5D)]
    names2 = [s[0x28 + i * 16: 0x28 + i * 16 + 15].split(b"\0")[0].decode("latin-1") for s in later for i in range(4)]
    r2 = []
    for _ in range(60):
        r2 = q("SELECT payload FROM circuit_race WHERE number % 262144 = %s", (second,))
        if r2:
            break
        time.sleep(1)
    check("second_session_reads_its_own_race", bool(names2) and r2 and all(n.encode() in r2[0][0] for n in names2 if n), names2)
    time.sleep(8)
    clear()
    burst([274])
    check("callback_after_session_end_gets_no_reply", not seen(0x5D, 0x5C))
    bot.close()
    game.kill()
    game.wait(30)

    # setting off: nothing starts
    time.sleep(100)
    text = open(conf, encoding="utf8").read()
    assert "chocobo_racing_spectator: 1" in text
    open(conf, "w", encoding="utf8").write(text.replace("chocobo_racing_spectator: 1", "chocobo_racing_spectator: 0"))
    game = start_map(2)
    time.sleep(45)
    for attempt in range(3):
        try:
            bot = McpBot(*ACCT, tag="C%d" % attempt, unpooled=True)
            bot.start(settle=30)
            break
        except Exception:
            time.sleep(100)
    bot.gm(GRAND, settle=15)
    clear()
    time.sleep(70)
    check("setting_off_no_session", not [1 for op, d in seen(0x34) if int.from_bytes(d[0x2C:0x2E], "little") == 210])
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
                       if ("racing" in ln.lower() or "choco" in ln.lower()) and ("[Error]" in ln or "failed" in ln.lower())]
    check("no_racing_lua_errors", not errors, errors[:2])
    failed = sum(not r["pass"] for r in results)
    json.dump({"results": results, "failed": failed}, open(os.path.join(OUT, "results.json"), "w"), indent=1)
    print("SUMMARY %d checks, %d failed" % (len(results), failed))
    sys.exit(bool(failed))
