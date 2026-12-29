"""Event 210 playback probe, headless: exchange, one-shot gate and recovery on a disposable stack. No rendering.

  bash tools/tests/chocobo-racing-integration/stack.sh up <racing.conf>
  py -3 -B tools/tests/chocobo-racing-integration/live_playback.py <out_dir>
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
ZONE, POS = 70, "!pos -65 -14.5 -120 70"                        # inside the grandstand bounds of the probe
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
charid = 0


def start_map(number, armed):
    env = dict(os.environ)
    if armed:
        env.update(DSP_CHOC_PLAYBACK_ONCE="1", DSP_CHOC_PLAYBACK_CHAR=str(charid))
    log = open(os.path.join(OUT, "map%d.log" % number), "w")
    process = subprocess.Popen([os.path.join(RUN, "DSGame-server_64.exe"), "--ip", "127.0.0.1", "--port", "56335"], cwd=RUN,
                               env=env, stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT)
    time.sleep(45)
    return process


def login():
    client = McpBot(*ACCT, tag="C", unpooled=True)
    client.start(settle=30)
    return client


def seen(*opcodes):
    return [(int(e["opcode"], 16), bytes.fromhex(e["Hex"])) for e in bot.tool("event_trace", max=256)
            if e["Dir"] == "in" and int(e["opcode"], 16) in opcodes]


def clear():
    bot.tool("event_trace", clear=True)


def play():
    clear()
    bot.gm("!chocoboplayback", settle=5)
    return seen(0x34, 0x69)


def snapshot():
    return (q("SELECT pos_zone, gmlevel, nation FROM chars WHERE charid=%s", (charid,)),
            q("SELECT location, slot, itemId, quantity FROM char_inventory WHERE charid=%s ORDER BY location, slot", (charid,)),
            q("SELECT quests, keyitems, missions FROM chars WHERE charid=%s", (charid,)))


def position():
    return tuple(round(float(v)) for v in q("SELECT pos_x, pos_y, pos_z FROM chars WHERE charid=%s", (charid,))[0])


try:
    game = start_map(1, False)
    bot = login()
    charid = q("SELECT c.charid FROM chars c JOIN accounts a ON a.id=c.accid WHERE a.login=%s", (ACCT[0],))[0][0]
    q("UPDATE chars SET gmlevel=1 WHERE charid=%s", (charid,))
    bot.close()
    time.sleep(100)
    bot = login()
    bot.gm(POS, settle=15)
    check("unarmed_server_refuses", not play())
    bot.close()
    game.kill()
    game.wait(30)
    time.sleep(100)

    game = start_map(2, True)
    bot = login()
    bot.gm(POS, settle=15)
    before = snapshot()
    sent = play()
    events = [d for op, d in sent if op == 0x34]
    frames = [d for op, d in sent if op == 0x69]
    check("start_event_and_six_frames", len(events) == 1 and len(frames) == 6, [(op, len(d)) for op, d in sent])
    check("start_event_is_210_flags_9", events and int.from_bytes(events[0][0x2C:0x2E], "little") == 210
          and int.from_bytes(events[0][0x2E:0x30], "little") == 9, events[0].hex() if events else "")
    # The test client ends an event by itself about 2 s after the first reply, so send the whole callback sequence at once.
    # Update packet 0x05B body: result at +4, mode at +10 (1 = update), event id at +14.
    clear()
    for option in (5, 274, 530, 17):
        body = bytearray(16)
        body[4:8] = option.to_bytes(4, "little")
        body[10:12] = (1).to_bytes(2, "little")
        body[14:16] = (210).to_bytes(2, "little")
        bot.tool("raw_send", id=0x5B, hex=bytes(body).hex())
        time.sleep(0.2)
    time.sleep(1)
    got = [op for op, _ in seen(0x5C, 0x5D, 0x52)]
    check("replies_to_options_5_274_530", got.count(0x5C) >= 3 and got.count(0x5D) >= 2, got)
    check("payout_option_17_gets_no_reply", got.count(0x5C) == 3, got)
    time.sleep(2)
    bot.tool("event_select", selection=0)
    time.sleep(3)
    check("client_end_releases", any(op == 0x52 for op, _ in seen(0x52)))
    check("second_play_refused", not play())
    check("character_unchanged_after_playback", snapshot() == before)

    # recovery from a stuck client: end the client without logging out, then restart the disposable map server
    bot.close()
    game.kill()
    game.wait(30)
    time.sleep(100)
    game = start_map(3, True)
    bot = login()
    bot.gm(POS, settle=15)
    before, spot = snapshot(), position()
    check("armed_again_only_after_restart", len(play()) == 7)
    bot.p.kill()                                                     # stuck client: no End, no logout
    bot.p.wait(30)
    bot = None
    game.kill()
    game.wait(30)
    time.sleep(100)
    game = start_map(4, False)
    bot = login()
    bot.gm("!pos -65 -14.5 -118 70", settle=20)
    talk = bot.tool("talk_to_npc", npcId=17064092)
    check("recovered_client_can_move_and_interact", talk.get("started") is True or position()[2] == -118, (talk, position()))
    check("character_unchanged_after_recovery", snapshot() == before)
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
    failed = sum(not r["pass"] for r in results)
    json.dump({"results": results, "failed": failed}, open(os.path.join(OUT, "results.json"), "w"), indent=1)
    print("SUMMARY %d checks, %d failed" % (len(results), failed))
    sys.exit(bool(failed))
