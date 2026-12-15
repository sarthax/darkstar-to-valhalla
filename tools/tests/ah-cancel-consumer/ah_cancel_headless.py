"""AH-TXN-1C headless handler qualification (disposable server stack only).

Drives synthetic xiheadless bots against a PRIVATE map/connect/search stack with its own MariaDB (ports 33921, 55xxx),
config switch ah_cancel_ledger=1, and checks the cancel handler's real effects in the database. Never touches the
live server. Usage:  py -3 ah_cancel_headless.py <out_dir> <xiheadless_tools_dir> <mcp_dll> <db_pw_file>
"""
import json
import os
import subprocess
import sys
import time

OUT, XTOOLS, DLL, PWFILE = sys.argv[1:5]
os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, XTOOLS)
DBPW = open(PWFILE).read().strip()
os.environ.update(XIBOT_MCP_DLL=DLL, XI_PORT_AUTH="55231", XI_PORT_DATA="55230", XI_PORT_VIEW="55001", XI_DSP_CREATE="1",
                  XI_TELEMETRY_DIR=os.path.join(OUT, "telemetry"), XIBOT_NAVMESH_DIR=os.path.join(OUT, "nonav"))
import mcp_client  # noqa: E402
import mysql.connector  # noqa: E402

mcp_client.OUT = OUT
from mcp_client import McpBot  # noqa: E402

results = []


def check(sc, name, ok, detail=""):
    results.append({"scenario": sc, "check": name, "pass": bool(ok), "detail": str(detail)[:300]})
    print("%s %s/%s %s" % ("PASS" if ok else "FAIL", sc, name, str(detail)[:160]))


def db():
    return mysql.connector.connect(host="127.0.0.1", port=33921, user="root", password=DBPW, database="dsph", autocommit=True)


def q(sql, args=()):
    c = db()
    k = c.cursor()
    k.execute(sql, args)
    rows = k.fetchall() if k.description else []
    k.close()
    c.close()
    return rows


def packet_ah(bot, action, slot=0):
    body = bytes([action, slot]) + bytes(54)   # 60-byte packet (size byte 0x1E)
    return bot.tool("send_raw", id=0x04E, bodyHex=body.hex())


def inv_qty(charid, item):
    r = q("SELECT IFNULL(SUM(quantity),0) FROM char_inventory WHERE charid=%s AND location=0 AND itemId=%s", (charid, item))
    return int(r[0][0])


def listing(lid):
    return q("SELECT id, itemid, seller FROM auction_house WHERE id=%s", (lid,))


def ledger(lid):
    r = q("SELECT state, IFNULL(claim_token,0), IFNULL(grant_slot,0) FROM ah_cancel_return WHERE listing_id=%s", (lid,))
    return r[0] if r else None


def bootstrap(accts):
    bots = []
    for i, (a, pw, ip) in enumerate(accts):
        b = McpBot(a, pw, ip, tag="boot_" + a)
        b.start(settle=30)
        bots.append(b)
    for b in bots:
        b.close()


ACCTS = [("xhl01", "xhl01pw", "127.0.0.31"), ("xhl02", "xhl02pw", "127.0.0.32")]

chars = {}
booted = False
if not q("SELECT 1 FROM chars LIMIT 1"):
    print("bootstrap: creating accounts and characters")
    bootstrap(ACCTS)
    booted = True
for a, _, _ in ACCTS:
    r = q("SELECT c.charid FROM chars c JOIN accounts x ON x.id=c.accid WHERE x.login=%s", (a,))
    chars[a] = int(r[0][0]) if r else None
check("setup", "characters_created", all(chars.values()), chars)
A, B = chars["xhl01"], chars["xhl02"]

rare = q("SELECT itemid FROM item_basic WHERE (flags & 32768) <> 0 AND itemid BETWEEN 12000 AND 13000 LIMIT 1")[0][0]
inv_size = int(q("SELECT inventory FROM char_storage WHERE charid=%s", (B,))[0][0])
# synthetic fixtures (bags are loaded at login, so seed before the characters log in again)
q("UPDATE chars SET gmlevel=1 WHERE charid IN (%s,%s)", (A, B))
def free_slots(charid):
    used = {int(r[0]) for r in q("SELECT slot FROM char_inventory WHERE charid=%s AND location=0", (charid,))}
    return [s for s in range(1, inv_size + 1) if s not in used]


q("INSERT INTO char_inventory (charid, location, slot, itemId, quantity) VALUES (%s, 0, %s, %s, 1)", (A, free_slots(A)[0], rare))
for s in free_slots(B):
    q("INSERT INTO char_inventory (charid, location, slot, itemId, quantity) VALUES (%s, 0, %s, 4098, 1)", (B, s))
now = int(time.time())


def seed_listing(lid, seller, item, price=1000):
    q("INSERT INTO auction_house (id, itemid, stack, seller, seller_name, date, price) VALUES (%s,%s,0,%s,'synth',%s,%s)", (lid, item, seller, now, price))


seed_listing(9001, A, 4096)     # H1 normal cancel
seed_listing(9004, B, 4096)     # H4 full bag
base_gil = q("SELECT IFNULL(SUM(quantity),0) FROM char_inventory WHERE charid=%s AND location=0 AND itemId=65535", (A,))[0][0]
if booted:
    print("waiting for the session cooldown before relogin")
    time.sleep(100)

botA = McpBot(*ACCTS[0], tag="A")
botA.start(settle=30)
botB = McpBot(*ACCTS[1], tag="B")
botB.start(settle=30)
mapfacts = {"inv_size": inv_size, "rare": rare}

if os.environ.get("AH_MODE") == "legacy":  # map started with ah_cancel_ledger=0: the legacy delete-then-AddItem path must still work
    try:
        before = inv_qty(A, 4096)
        packet_ah(botA, 0x05)
        time.sleep(2)
        packet_ah(botA, 0x0C, 0)
        time.sleep(4)
        check("L1", "legacy_listing_removed_item_returned", listing(9001) == [] and inv_qty(A, 4096) == before + 1, (before, inv_qty(A, 4096)))
        check("L1", "no_ledger_row_on_legacy_path", q("SELECT COUNT(*) FROM ah_cancel_return WHERE listing_id=9001")[0][0] == 0)
    finally:
        for b in (botA, botB):
            try:
                b.close()
            except Exception:
                pass
        summary = {"passed": sum(r["pass"] for r in results), "failed": sum(not r["pass"] for r in results), "total": len(results)}
        json.dump({"summary": summary, "results": results}, open(os.path.join(OUT, "headless-legacy-results.json"), "w"), indent=1, default=str)
        print("SUMMARY", summary)
    sys.exit(1 if summary["failed"] else 0)

try:
    # H1 normal cancel returns the item directly through the ledger
    before = inv_qty(A, 4096)
    packet_ah(botA, 0x05)
    time.sleep(2)
    packet_ah(botA, 0x0C, 0)
    time.sleep(4)
    check("H1", "listing_removed", listing(9001) == [])
    lg = ledger(9001)
    check("H1", "ledger_state3_with_token", lg is not None and lg[0] == 3 and lg[1] != 0, lg)
    check("H1", "item_in_inventory_once", inv_qty(A, 4096) == before + 1, (before, inv_qty(A, 4096)))
    # H2 repeat cancel with the stale history slot: nothing changes
    packet_ah(botA, 0x0C, 0)
    time.sleep(3)
    check("H2", "no_second_return", inv_qty(A, 4096) == before + 1 and q("SELECT COUNT(*) FROM ah_cancel_return WHERE listing_id=9001")[0][0] == 1)

    # H3 Rare duplicate: refused, listing stays, no ledger row
    seed_listing(9002, A, rare)
    packet_ah(botA, 0x05)
    time.sleep(2)
    packet_ah(botA, 0x0C, 0)
    time.sleep(4)
    check("H3", "rare_refused_listing_stays", listing(9002) != [] and ledger(9002) is None and inv_qty(A, rare) == 1)

    # H4 full bag: refused, listing stays, no ledger row, nothing added
    packet_ah(botB, 0x05)
    time.sleep(2)
    packet_ah(botB, 0x0C, 0)
    time.sleep(4)
    check("H4", "full_bag_refused_listing_stays", listing(9004) != [] and ledger(9004) is None and inv_qty(B, 4096) == 0)

    # H5 sweep grants an owed obligation (listing already gone) on the next history request
    q("INSERT INTO ah_cancel_return (listing_id,seller,itemid,stack,price,listed_at,state,created_at,updated_at) VALUES (9003,%s,4097,0,500,%s,0,UNIX_TIMESTAMP(),UNIX_TIMESTAMP())", (A, now))
    packet_ah(botA, 0x05)
    time.sleep(4)
    lg = ledger(9003)
    check("H5", "sweep_granted_once", lg is not None and lg[0] == 3 and inv_qty(A, 4097) == 1, (lg, inv_qty(A, 4097)))
    packet_ah(botA, 0x05)
    time.sleep(4)
    check("H5", "second_sweep_no_regrant", inv_qty(A, 4097) == 1)

    # H6 a stuck full-bag obligation is retried, not lost: owed row for B stays state 0 while the bag is full
    q("INSERT INTO ah_cancel_return (listing_id,seller,itemid,stack,price,listed_at,state,created_at,updated_at) VALUES (9005,%s,4097,0,500,%s,0,UNIX_TIMESTAMP(),UNIX_TIMESTAMP())", (B, now))
    packet_ah(botB, 0x05)
    time.sleep(4)
    lg = ledger(9005)
    check("H6", "full_bag_obligation_stays_pending", lg is not None and lg[0] == 0 and inv_qty(B, 4097) == 0, lg)

    # no duplicate inventory rows anywhere, no uncertain/attempting rows left behind
    dup = q("SELECT charid, location, slot, COUNT(*) FROM char_inventory GROUP BY charid, location, slot HAVING COUNT(*) > 1")
    check("final", "no_duplicate_inventory_slots", dup == [], dup)
    stuck = q("SELECT listing_id, state FROM ah_cancel_return WHERE state IN (1,2,4)")
    check("final", "no_claimed_attempting_or_uncertain_rows", stuck == [], stuck)
finally:
    for b in (botA, botB):
        try:
            b.close()
        except Exception:
            pass
    summary = {"passed": sum(r["pass"] for r in results), "failed": sum(not r["pass"] for r in results), "total": len(results)}
    json.dump({"summary": summary, "results": results, "facts": mapfacts}, open(os.path.join(OUT, "headless-results.json"), "w"), indent=1, default=str)
    print("SUMMARY", summary)
sys.exit(1 if summary["failed"] else 0)
