"""Crying handkerchief on real DSConnect + DSGame with the XIHeadless test client (disposable stack only).

  bash tools/tests/chocobo-raising/stack.sh up <extra.conf>
  py -3 tools/tests/chocobo-raising/live_handkerchief.py <out_dir>      (from the repository root)
  bash tools/tests/chocobo-raising/stack.sh down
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
NPC, ZONE, POS = 17764419, 241, "!pos 129 -5.35 -117 241"      # Pulonono, Windurst Woods (location 3)
results = []


def q(sql, args=()):
    k = db.cursor()
    k.execute(sql, args)
    r = k.fetchall() if k.description else []
    k.close()
    return r


def check(name, ok, detail=""):
    results.append({"check": name, "pass": bool(ok), "detail": str(detail)[:300]})
    print("%s %s %s" % ("PASS" if ok else "FAIL", name, str(detail)[:200]), flush=True)


log = open(os.path.join(OUT, "map.log"), "w")
game = subprocess.Popen([os.path.join(RUN, "DSGame-server_64.exe"), "--ip", "127.0.0.1", "--port", "56335"], cwd=RUN,
                        stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT)
bot = None


def var():
    r = q("SELECT value FROM char_vars WHERE charid=%s AND varname='ChocoboHandkerchief'", (charid,))
    return int(r[0][0]) if r else 0


def age(days):
    q("UPDATE char_chocobos SET created=NOW() - INTERVAL %s SECOND WHERE charid=%s", (days * 86400 + 100, charid))


def talk():
    bot.tool("event_trace", clear=True)
    r = bot.tool("talk_to_npc", npcId=NPC)
    time.sleep(3)
    return r


def update(option):
    r = bot.tool("event_update", option=option)
    assert "unknown tool" not in str(r).lower(), r
    print("update", option, str(r)[:200], flush=True)
    time.sleep(1.5)


def finish():
    bot.tool("event_select", selection=0)
    time.sleep(3)


def chick():
    return q("SELECT stage, conditions, last_update_age FROM char_chocobos WHERE charid=%s", (charid,))[0]


try:
    time.sleep(45)
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    charid = q("SELECT c.charid FROM chars c JOIN accounts a ON a.id=c.accid WHERE a.login=%s", (ACCT[0],))[0][0]
    q("UPDATE chars SET gmlevel=5 WHERE charid=%s", (charid,))
    bot.close()
    time.sleep(100)                                                   # session cooldown before relogin
    bot = McpBot(*ACCT, tag="C", unpooled=True)
    bot.start(settle=30)
    q("INSERT INTO char_chocobos (charid,first_name,last_name,sex,last_update_age,stage,location,color,strength,endurance,discernment,"
      "receptivity,affection,energy,satisfaction,conditions,ability1,ability2,personality,weather_preference,hunger,care_plan,held_item) "
      "VALUES (%s,'Test','Bird',0,1,2,3,0,10,10,10,10,100,100,50,0,0,0,0,0,255,0,0)", (charid,))
    age(7)
    bot.gm(POS, settle=10)
    r = talk()
    check("day7_trainer_event", r.get("started") is True, r)
    check("day7_given", var() == 1, var())
    check("day7_crying_condition", chick()[1] & (1 << 11), chick())
    finish()
    age(8)
    talk()
    check("day8_report_day_passed", var() == 5, var())
    update(214)
    check("same_zone_not_taken", var() == 5, var())
    finish()
    bot.gm("!zone 100", settle=20)
    zone = lambda: q("SELECT pos_zone FROM chars WHERE charid=%s", (charid,))[0][0]
    check("left_the_zone", zone() == 100, zone())
    bot.gm(POS, settle=20)
    r = talk()
    check("back_at_trainer", zone() == ZONE and r.get("started") is True, (zone(), r))
    update(214)
    check("after_zone_taken_back", var() == 2, var())                   # requires the key item to have been granted
    finish()
    age(9)
    talk()
    check("cured_report_consumed", var() == 3, var())
    for option in (248, 504, 246, 246):
        update(option)
    finish()
    check("cured_chick_not_crying", not chick()[1] & (1 << 11), chick())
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
    game.kill()
    game.wait(30)
    log.close()
    errors = [ln for ln in open(os.path.join(OUT, "map.log"), errors="replace") if "[Error]" in ln and "choco" in ln.lower()]
    check("no_chocobo_lua_errors", not errors, errors[:2])
    failed = sum(not r["pass"] for r in results)
    json.dump({"results": results, "failed": failed}, open(os.path.join(OUT, "results.json"), "w"), indent=1)
    print("SUMMARY %d checks, %d failed" % (len(results), failed))
    sys.exit(bool(failed))
