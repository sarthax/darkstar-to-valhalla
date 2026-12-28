"""Abrupt stop of a racing map server, then restart on the same database (bounded recovery, nothing corrupt).

A graceful Ctrl+C stop could not be driven headlessly here (the signal reached the console but the server kept running);
clean-shutdown behaviour is therefore unqualified; see RELEASE-CANDIDATE.md.

  bash tools/tests/chocobo-racing-integration/stack.sh up <racing.conf>
  py -3 -B tools/tests/chocobo-racing-integration/live_hardstop.py <out_dir>
  bash tools/tests/chocobo-racing-integration/stack.sh down
"""
import json, os, signal, subprocess, sys, time
import mysql.connector

ROOT = os.getcwd()
RUN = os.path.join(ROOT, "tmp", "hl2", "run")
OUT = os.path.abspath(sys.argv[1]); os.makedirs(OUT, exist_ok=True)
pw = open(os.path.join(ROOT, "tmp", "hl2", ".pw")).read().strip()
results = []


def check(name, ok, detail=""):
    results.append({"name": name, "pass": bool(ok)}); print(("PASS" if ok else "FAIL"), name, detail)


def q(sql):
    c = mysql.connector.connect(host="127.0.0.1", port=33931, user="root", password=pw, database="dsph")
    k = c.cursor(); k.execute(sql); r = k.fetchall() if k.description else []; c.close(); return r


def start(n):
    log = open(os.path.join(OUT, "map%d.log" % n), "w")
    return subprocess.Popen([os.path.join(RUN, "DSGame-server_64.exe"), "--ip", "127.0.0.1", "--port", "56335"], cwd=RUN,
                            stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT,
                            creationflags=0)


game = start(1)
time.sleep(75)                                  # two 30 s races pass
before = q("SELECT status, COUNT(*) FROM circuit_race GROUP BY status")
check("races_ran_before_shutdown", any(s == "completed" for s, _ in before), before)
game.kill()                                     # abrupt stop, as a crash or power cut
game.wait(30)
after = q("SELECT status, COUNT(*) FROM circuit_race GROUP BY status")
check("no_race_left_corrupt", q("SELECT COUNT(*) FROM circuit_race WHERE quarantined <> 0")[0][0] == 0, after)
game = start(2)
time.sleep(60)
resumed = q("SELECT COUNT(*) FROM circuit_race WHERE status='completed'")[0][0]
check("restart_resumes_and_completes_races", resumed > sum(c for s, c in before if s == "completed"), (before, resumed))
check("restart_has_no_quarantine", q("SELECT COUNT(*) FROM circuit_race WHERE quarantined <> 0")[0][0] == 0)
game.kill(); game.wait(30)
failed = sum(not r["pass"] for r in results)
json.dump({"results": results, "failed": failed}, open(os.path.join(OUT, "results.json"), "w"), indent=1)
print("SUMMARY %d checks, %d failed" % (len(results), failed)); sys.exit(bool(failed))
