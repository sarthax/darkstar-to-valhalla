"""Spectator lifecycle: two simultaneous spectators, a disconnect, zoning during playback and later participation.

  (same stack as live_spectator.py: stack.sh up <racing.conf + chocobo_racing_spectator: 1>)
  py -3 -B tools/tests/chocobo-racing-integration/live_spectator_lifecycle.py <out_dir>

Original header: Recurring-race spectator playback on real DSConnect + DSGame with the headless client (disposable stack only).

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


bot = game = botb = None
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



ACCT_B = ("xhl02", "xhl02pw", "127.0.0.32")


def mine(b):
    return [(int(e["opcode"], 16), raw(e)) for e in b.tool("event_trace", max=512) if e["dir" if "dir" in e else "Dir"] == "in"]


def got(b, opcode):
    return [d for op, d in mine(b) if op == opcode]


def wait_start(b, seconds):
    for _ in range(seconds * 2):
        s = [d for d in got(b, 0x34) if int.from_bytes(d[0x2C:0x2E], "little") == 210]
        if s:
            return s
        time.sleep(0.5)
    return []


def names_of(b):
    return [s[0x28 + i * 16: 0x28 + i * 16 + 15].split(b"\0")[0].decode("latin-1") for s in got(b, 0x5D) for i in range(4)]


try:
    game = start_map(1)
    time.sleep(45)
    ids = []
    for acct, tag in ((ACCT, "A"), (ACCT_B, "B")):
        b = McpBot(*acct, tag=tag, unpooled=True)
        b.start(settle=30)
        ids.append(q("SELECT c.charid FROM chars c JOIN accounts a ON a.id=c.accid WHERE a.login=%s", (acct[0],))[0][0])
        q("UPDATE chars SET gmlevel=5 WHERE charid=%s", (ids[-1],))
        b.close()
    time.sleep(100)
    bot = McpBot(*ACCT, tag="A", unpooled=True); botb = McpBot(*ACCT_B, tag="B", unpooled=True)
    bot.start(settle=30); botb.start(settle=30)
    bot.gm(GRAND, settle=8); botb.gm("!pos -66 -14.5 -121 70", settle=8)

    def reset():
        for b in (bot, botb):
            if b:
                b.tool("event_trace", clear=True)

    # 1: both seated spectators get a session for the same race
    reset()
    sa, sb = wait_start(bot, 80), wait_start(botb, 5)
    check("both_spectators_get_a_session", bool(sa) and bool(sb))
    da = int.from_bytes(sa[0][0x08:0x0C], "little") if sa else 0
    db_ = int.from_bytes(sb[0][0x08:0x0C], "little") if sb else 1
    check("same_race_for_both", da == db_, (da, db_))
    time.sleep(1)
    check("six_frames_each", len(got(bot, 0x69)) == 6 and len(got(botb, 0x69)) == 6)
    # 2: A is answered from its own copy while B is still seated, then B disconnects mid-session
    burst([274])
    check("first_spectator_answered", len(got(bot, 0x5D)) == 1 and len(names_of(bot)) >= 4, names_of(bot))
    botb.close(); botb = None
    # 3: next race: A gets a new session (subsequent participation) and zones away during playback
    reset()
    s2 = wait_start(bot, 70)
    check("other_spectator_disconnect_does_not_stop_next_session", bool(s2))
    bot.gm(OUTSIDE.replace("-311 -4 -430.4 70", "129 -5.35 -117 241"), settle=12)
    where = q("SELECT pos_zone FROM chars WHERE charid=%s", (ids[0],))[0][0]
    reset()
    burst([5, 274])
    check("zoned_player_gets_no_playback_reply", where == 241 and not got(bot, 0x5C) and not got(bot, 0x5D), where)
    # 4: back in the grandstand the player is a fresh spectator at the next race
    bot.gm(GRAND, settle=12)
    reset()
    s3 = wait_start(bot, 80)
    check("participates_again_after_zoning", bool(s3))
    time.sleep(1)
    check("fresh_session_fully_answered", (burst([5, 274, 530, 17]) or True) and len(got(bot, 0x5C)) == 4)
    alive = game.poll() is None
    check("map_server_alive", alive)
except Exception as e:
    import traceback
    traceback.print_exc()
    check("run_completed", False, repr(e))
finally:
    for b in (bot, botb):
        try:
            if b:
                b.close()
        except Exception:
            pass
    if game:
        game.kill()
        game.wait(30)
    errors = [ln for ln in open(os.path.join(OUT, "map1.log"), errors="replace")
              if ("racing" in ln.lower() or "choco" in ln.lower()) and ("[Error]" in ln or "failed" in ln.lower())]
    check("no_racing_lua_errors", not errors, errors[:2])
    failed = sum(not r["pass"] for r in results)
    json.dump({"results": results, "failed": failed}, open(os.path.join(OUT, "results.json"), "w"), indent=1)
    print("SUMMARY %d checks, %d failed" % (len(results), failed))
    sys.exit(bool(failed))
