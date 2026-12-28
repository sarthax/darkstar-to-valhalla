"""Map-loop cost of the racing tick at the normal 900 s period, with and without a controlled database stall.

  bash tools/tests/chocobo-racing-integration/stack.sh up <conf with only enabled + integrity key>
  py -3 -B tools/tests/chocobo-racing-integration/live_tickload.py <out_dir>
Phase 1 (2.5 min incl. server start): undisturbed.  Phase 2: LOCK TABLES circuit_clock WRITE for 70 s (spans a checkpoint) twice.
Reads the [ChocoboRacing] tick lines the server logs.  Disposable stack only.
"""
import os, re, subprocess, sys, time
import mysql.connector

RUN = os.path.join(os.getcwd(), "tmp", "hl2", "run")
OUT = os.path.abspath(sys.argv[1]); os.makedirs(OUT, exist_ok=True)
pw = open(os.path.join(os.getcwd(), "tmp", "hl2", ".pw")).read().strip()
log = os.path.join(OUT, "map.log")
game = subprocess.Popen([os.path.join(RUN, "DSGame-server_64.exe"), "--ip", "127.0.0.1", "--port", "56335"], cwd=RUN,
                        stdin=subprocess.DEVNULL, stdout=open(log, "w"), stderr=subprocess.STDOUT)
try:
    time.sleep(150)
    for _ in range(2):
        c = mysql.connector.connect(host="127.0.0.1", port=33931, user="root", password=pw, database="dsph")
        k = c.cursor(); k.execute("LOCK TABLES circuit_clock WRITE"); time.sleep(70); k.execute("UNLOCK TABLES"); c.close()
        time.sleep(40)
    time.sleep(310)
finally:
    game.kill(); game.wait(30)
text = open(log, errors="replace").read()
print("\n".join(l for l in text.splitlines() if "ChocoboRacing" in l or "unreachable" in l)[-3000:])
