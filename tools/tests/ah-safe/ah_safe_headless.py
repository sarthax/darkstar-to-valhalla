"""AH-SAFE-1 headless: zero-price sale / cancel duplication (disposable server stack only).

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
EXPECT = os.environ.get("AH_EXPECT", "fixed")      # "bug" documents the unfixed behaviour, "fixed" asserts the fix
chars = {}
booted = False
if not q("SELECT 1 FROM chars LIMIT 1"):
    bootstrap(ACCTS)
    booted = True
for a, _, _ in ACCTS:
    r = q("SELECT c.charid FROM chars c JOIN accounts x ON x.id=c.accid WHERE x.login=%s", (a,))
    chars[a] = int(r[0][0]) if r else None
check("setup", "characters_created", all(chars.values()), chars)
A, B = chars["xhl01"], chars["xhl02"]
q("UPDATE chars SET gmlevel=1 WHERE charid IN (%s,%s)", (A, B))
inv_size = int(q("SELECT inventory FROM char_storage WHERE charid=%s", (B,))[0][0])


def free_slots(charid):
    used = {int(r[0]) for r in q("SELECT slot FROM char_inventory WHERE charid=%s AND location=0", (charid,))}
    return [s for s in range(1, inv_size + 1) if s not in used]


ITEM = 4096
slotA = free_slots(A)[0]
q("INSERT INTO char_inventory (charid, location, slot, itemId, quantity) VALUES (%s, 0, %s, %s, 1)", (A, slotA, ITEM))
q("UPDATE char_inventory SET quantity=1000 WHERE charid IN (%s,%s) AND location=0 AND slot=0", (A, B))
now = int(time.time())
if booted:
    time.sleep(100)
botA = McpBot(*ACCTS[0], tag="A")
botA.start(settle=30)
botB = McpBot(*ACCTS[1], tag="B")
botB.start(settle=30)


def body(action, price=0, slot=0, itemid=0, qty=0, buy=False):
    b = bytearray(56)
    b[0] = action
    b[4:8] = price.to_bytes(4, "little")
    if buy:
        b[8:10] = itemid.to_bytes(2, "little")
    else:
        b[8] = slot
        b[10:12] = itemid.to_bytes(2, "little")
    b[12] = qty
    return bytes(b)


def raw(bot, b):
    return bot.tool("send_raw", id=0x04E, bodyHex=b.hex())


def count(charid, item=ITEM):
    return inv_qty(charid, item)


try:
    assert count(A) == 1 and count(B) == 0
    # S1 sell at price 0 through the real handler
    raw(botA, body(0x0B, price=0, slot=slotA, itemid=ITEM, qty=1))
    time.sleep(3)
    rows = q("SELECT id, price, sale, buyer_name FROM auction_house WHERE seller=%s", (A,))
    if EXPECT == "bug":
        check("S1", "unfixed_accepts_price_zero_listing", len(rows) == 1 and rows[0][1] == 0, rows)
        lid = rows[0][0]
        # S2 B buys it at 0
        raw(botB, body(0x0E, price=0, itemid=ITEM, qty=1, buy=True))
        time.sleep(3)
        rows = q("SELECT id, price, sale, buyer_name FROM auction_house WHERE id=%s", (lid,))
        check("S2", "sold_row_still_looks_unsold", rows and rows[0][2] == 0 and rows[0][3] is not None, rows)
        check("S2", "buyer_got_item", count(B) == 1, count(B))
        # S3 seller opens history and cancels the already-sold listing
        packet_ah(botA, 0x05)
        time.sleep(3)
        packet_ah(botA, 0x0C, 0)
        time.sleep(4)
        check("S3", "DUPLICATION_seller_gets_item_back_too", count(A) == 1 and count(B) == 1, (count(A), count(B)))
    else:
        check("S1", "price_zero_listing_refused", rows == [], rows)
        check("S1", "item_and_gil_untouched", count(A) == 1 and inv_qty(A, 65535) == 1000, (count(A), inv_qty(A, 65535)))
        # S2 defense in depth: a row that was sold at price 0 (buyer set, sale 0) must not be cancelable
        q("INSERT INTO auction_house (id, itemid, stack, seller, seller_name, date, price, buyer_name, sale, sell_date) VALUES (9301,%s,0,%s,'synth',%s,0,'xhl02',0,%s)", (ITEM, A, now, now))
        q("INSERT INTO auction_house (id, itemid, stack, seller, seller_name, date, price) VALUES (9302,%s,0,%s,'synth',%s,1000)", (ITEM, A, now))
        packet_ah(botA, 0x05)
        time.sleep(3)
        packet_ah(botA, 0x0C, 0)      # slot 0 = listing 9301 (sold at zero)
        time.sleep(4)
        check("S2", "sold_at_zero_not_cancelled", q("SELECT COUNT(*) FROM auction_house WHERE id=9301")[0][0] == 1 and count(A) == 1, count(A))
        check("S2", "no_ledger_row_for_sold", q("SELECT COUNT(*) FROM ah_cancel_return WHERE listing_id=9301")[0][0] == 0)
        # S3 an ordinary unsold listing still cancels and returns once
        packet_ah(botA, 0x0C, 1)
        time.sleep(4)
        check("S3", "ordinary_cancel_still_works", q("SELECT COUNT(*) FROM auction_house WHERE id=9302")[0][0] == 0 and count(A) == 2 and ledger(9302) is not None and ledger(9302)[0] == 3, (count(A), ledger(9302)))
        # S4 a normal priced sale still lists
        raw(botB, body(0x0B, price=0, slot=1, itemid=ITEM, qty=1))   # nothing in B slot 1 -> must stay refused, no crash
        time.sleep(2)
        check("S4", "bad_slot_sell_refused", q("SELECT COUNT(*) FROM auction_house WHERE seller=%s", (B,))[0][0] == 0)
        dup = q("SELECT charid, location, slot, COUNT(*) FROM char_inventory GROUP BY charid, location, slot HAVING COUNT(*) > 1")
        check("final", "no_duplicate_inventory_slots", dup == [], dup)
finally:
    for b in (botA, botB):
        try:
            b.close()
        except Exception:
            pass
    summary = {"passed": sum(r["pass"] for r in results), "failed": sum(not r["pass"] for r in results), "total": len(results)}
    json.dump({"summary": summary, "results": results, "mode": EXPECT}, open(os.path.join(OUT, "safe-%s-results.json" % EXPECT), "w"), indent=1, default=str)
    print("SUMMARY", summary)
sys.exit(1 if summary["failed"] else 0)
