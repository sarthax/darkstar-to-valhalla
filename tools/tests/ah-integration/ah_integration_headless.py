"""AH integration headless qualification: paged display + ledger cancel (disposable server stack only).

Drives synthetic xiheadless bots against a PRIVATE map/connect/search stack with its own MariaDB (ports 33931, 55xxx),
config switch ah_cancel_ledger=1, and checks the cancel handler's real effects in the database. Never touches the
live server. Usage:  py -3 ah_integration_headless.py <out_dir> <xiheadless_tools_dir> <mcp_dll> <db_pw_file>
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
os.environ.update(XIBOT_MCP_DLL=DLL, XI_PORT_AUTH="55331", XI_PORT_DATA="55330", XI_PORT_VIEW="55101", XI_DSP_CREATE="1",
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
    return mysql.connector.connect(host="127.0.0.1", port=33931, user="root", password=DBPW, database="dsph", autocommit=True)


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


for i in range(10):                     # 10 listings for A: two pages of 7 + 3 (ids 9001..9010, listing 9005 is the Rare)
    seed_listing(9001 + i, A, rare if i == 4 else 4096)
seed_listing(9101, B, 4096)             # B has a full bag
if booted:
    print("waiting for the session cooldown before relogin")
    time.sleep(100)
botA = McpBot(*ACCTS[0], tag="A")
botA.start(settle=30)
botB = McpBot(*ACCTS[1], tag="B")
botB.start(settle=30)


def paged_cancel(bot, slot, arm=True):
    if arm:
        packet_ah(bot, 0x0D, slot)      # probe arms the slot (client does this before the cancel button)
        time.sleep(1.5)
    packet_ah(bot, 0x0C, slot)
    time.sleep(3.5)


def reopen(bot):
    time.sleep(1.8)                     # paged refresh cooldown is 1.5 s
    packet_ah(bot, 0x05)
    time.sleep(3)


def chat_tail(bot, n=8):
    try:
        return str(bot.tool("recent_chat", limit=n))
    except Exception as e:
        return "chat-unavailable:" + str(e)


try:
    packet_ah(botA, 0x05)
    time.sleep(3)
    c = chat_tail(botA)
    check("P0", "page_notice_shows_two_pages", "Page 1 of 2" in c and "of 10" in c, c[-200:])
    ok_before = inv_qty(A, 4096)
    # P1 cancel page-1 slot 0 (listing 9001) through the paged path + ledger
    paged_cancel(botA, 0)
    lg = ledger(9001)
    check("P1", "listing_removed", listing(9001) == [])
    check("P1", "ledger_state3_with_token", lg is not None and lg[0] == 3 and lg[1] != 0, lg)
    check("P1", "item_returned_once", inv_qty(A, 4096) == ok_before + 1, (ok_before, inv_qty(A, 4096)))
    # P2 repeat cancel on the same slot: the page was invalidated, nothing may be granted twice
    paged_cancel(botA, 0, arm=False)
    check("P2", "repeat_no_second_return", inv_qty(A, 4096) == ok_before + 1 and q("SELECT COUNT(*) FROM ah_cancel_return WHERE listing_id=9001")[0][0] == 1)
    # P3 unarmed cancel is refused
    reopen(botA)
    paged_cancel(botA, 1, arm=False)
    check("P3", "unarmed_cancel_refused", listing(9002) != [] and ledger(9002) is None)
    # P4 navigate to page 2 and cancel a listing that history LIMIT 7 would never have shown
    botA.tool("say", message="!ahpage 2")
    time.sleep(1)
    reopen(botA)
    c = chat_tail(botA)
    check("P4", "page2_displayed", "Page 2 of 2" in c, c[-200:])
    q4 = inv_qty(A, 4096)
    paged_cancel(botA, 0)               # page 2 slot 0 = listing 9009 (9 left: 9002..9010; page 1 = 9002..9008)
    lg = ledger(9009)
    check("P4", "page2_listing_cancelled_via_ledger", listing(9009) == [] and lg is not None and lg[0] == 3 and lg[1] != 0, lg)
    check("P4", "page2_item_returned_once", inv_qty(A, 4096) == q4 + 1, (q4, inv_qty(A, 4096)))
    check("P4", "other_listings_untouched", all(listing(i) != [] for i in (9002, 9003, 9004, 9005, 9006, 9007, 9008, 9010)))
    # P5 Rare duplicate (listing 9005, page 1 slot 3): refused, listing stays, no ledger row
    botA.tool("say", message="!ahpage 1")
    time.sleep(1)
    reopen(botA)
    paged_cancel(botA, 3)
    check("P5", "rare_refused_listing_stays", listing(9005) != [] and ledger(9005) is None and inv_qty(A, rare) == 1)
    # P6 full bag: refused, listing stays
    packet_ah(botB, 0x05)
    time.sleep(3)
    paged_cancel(botB, 0)
    check("P6", "full_bag_refused_listing_stays", listing(9101) != [] and ledger(9101) is None and inv_qty(B, 4096) == 0)
    # P7 opening the display sweeps an owed return exactly once
    q("INSERT INTO ah_cancel_return (listing_id,seller,itemid,stack,price,listed_at,state,created_at,updated_at) VALUES (9201,%s,4097,0,500,%s,0,UNIX_TIMESTAMP(),UNIX_TIMESTAMP())", (A, now))
    reopen(botA)
    lg = ledger(9201)
    check("P7", "open_sweeps_owed_once", lg is not None and lg[0] == 3 and inv_qty(A, 4097) == 1, (lg, inv_qty(A, 4097)))
    reopen(botA)
    check("P7", "second_open_no_regrant", inv_qty(A, 4097) == 1)
    dup = q("SELECT charid, location, slot, COUNT(*) FROM char_inventory GROUP BY charid, location, slot HAVING COUNT(*) > 1")
    check("final", "no_duplicate_inventory_slots", dup == [], dup)
    stuck = q("SELECT listing_id, state FROM ah_cancel_return WHERE state IN (1,2,4)")
    check("final", "no_claimed_attempting_or_uncertain_rows", stuck == [], stuck)
    check("final", "ledger_rows_match_cancels", sorted(r[0] for r in q("SELECT listing_id FROM ah_cancel_return")) == [9001, 9009, 9201])
finally:
    for b in (botA, botB):
        try:
            b.close()
        except Exception:
            pass
    summary = {"passed": sum(r["pass"] for r in results), "failed": sum(not r["pass"] for r in results), "total": len(results)}
    json.dump({"summary": summary, "results": results}, open(os.path.join(OUT, "integration-results.json"), "w"), indent=1, default=str)
    print("SUMMARY", summary)
sys.exit(1 if summary["failed"] else 0)
