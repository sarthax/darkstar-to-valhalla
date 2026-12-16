#!/usr/bin/env python3
"""AH-RECOVERY-1: inspect and resolve Auction House obligations (purchase and cancellation ledgers).

  py -3 tools/ah_recovery.py report                       read-only reconciliation report
  py -3 tools/ah_recovery.py preflight                    read-only schema admission check
  py -3 tools/ah_recovery.py drain                        read-only; exit 0 only when the ledgers may be switched off
  py -3 tools/ah_recovery.py resolve KIND ID ACTION       PREVIEW ONLY
  py -3 tools/ah_recovery.py resolve KIND ID ACTION --authorize KIND:ID:ACTION --operator NAME --reason TEXT

KIND/ACTION:
  purchase settle      item delivered (state 3), seller not yet paid: pay the seller
  purchase completed   you verified the buyer WAS charged and HAS the item: mark delivered and pay the seller
  purchase cancel      you verified the buyer does NOT have the item: restore the listing. Add --refund if their gil was taken
  cancel   delivered   you verified the seller HAS the returned item
  cancel   redeliver   you verified the seller does NOT have it: queue it again (delivered when they next open the AH)

Connection comes from conf/map_darkstar.conf (--conf to change). Every change is one transaction, locked and re-checked,
and is recorded in ah_recovery_audit (sql/slices/ah-rc/ah_recovery_audit.sql). Verification of who holds what is YOUR job:
the report shows the current database facts, it cannot prove what happened.
"""
import argparse
import json
import re
import sys
import time

import mysql.connector

MIN_AGE = 300           # seconds: younger unfinished rows may still have a live server operation behind them
GIL = 65535
OPEN_NAMES = {0: "unpaid", 1: "claimed", 2: "attempting", 3: "granted", 4: "quarantined"}


class Refused(Exception):
    pass


def connect(path):
    cfg = {}
    for line in open(path, encoding="utf8", errors="replace"):
        m = re.match(r"\s*(mysql_\w+)\s*:\s*(\S+)", line)
        if m:
            cfg[m.group(1)] = m.group(2)
    return mysql.connector.connect(host=cfg["mysql_host"], port=int(cfg["mysql_port"]), user=cfg["mysql_login"],
                                   password=cfg["mysql_password"], database=cfg["mysql_database"], autocommit=False)


def rows(cur, sql, args=()):
    cur.execute(sql, args)
    return cur.fetchall() if cur.description else []


def has_table(cur, name):
    return bool(rows(cur, "SELECT 1 FROM information_schema.tables WHERE table_schema=DATABASE() AND table_name=%s", (name,)))


def who(cur, charid):
    r = rows(cur, "SELECT charname FROM chars WHERE charid=%s", (charid,))
    online = has_table(cur, "accounts_sessions") and bool(rows(cur, "SELECT 1 FROM accounts_sessions WHERE charid=%s", (charid,)))
    return {"id": charid, "name": r[0]["charname"] if r else None, "deleted": not r, "online": online}


def holds(cur, charid, itemid):
    inv = rows(cur, "SELECT IFNULL(SUM(quantity),0) n FROM char_inventory WHERE charid=%s AND itemId=%s", (charid, itemid))[0]["n"]
    gil = rows(cur, "SELECT quantity n FROM char_inventory WHERE charid=%s AND location=0 AND slot=0", (charid,))
    return {"item_quantity": int(inv), "gil": int(gil[0]["n"]) if gil else None}


def listing(cur, lid, lock=False):
    r = rows(cur, "SELECT id, seller, itemid, stack, price, sale, buyer_name FROM auction_house WHERE id=%s" + (" FOR UPDATE" if lock else ""), (lid,))
    return r[0] if r else None


def obligation(cur, kind, lid, lock=False):
    table = "ah_purchase_return" if kind == "purchase" else "ah_cancel_return"
    r = rows(cur, "SELECT *, UNIX_TIMESTAMP() - updated_at AS since_update, UNIX_TIMESTAMP() AS now_ts FROM %s WHERE listing_id=%%s%s"
             % (table, " FOR UPDATE" if lock else ""), (lid,))
    return r[0] if r else None


def age_of(row):
    stamp = row.get("updated_at") or row.get("created_at") or 0
    return int(row["now_ts"]) - int(stamp) if stamp else 10 ** 9


def describe(cur, kind, row):
    lid, char = int(row["listing_id"]), who(cur, int(row["seller"]))
    a = listing(cur, lid)
    out = {"kind": kind, "listing_id": lid, "state": int(row["state"]), "state_name": OPEN_NAMES.get(int(row["state"]), "?"),
           "buyer" if kind == "purchase" else "seller": char, "itemid": int(row["itemid"]), "gil": int(row["price"]),
           "age_seconds": age_of(row), "listing": None if a is None else {"sale": a["sale"], "reserved_for": a["buyer_name"]},
           "facts_now": holds(cur, char["id"], int(row["itemid"]))}
    if kind == "purchase":
        out["vendor"] = who(cur, int(row["vendor"]))
        if int(row["state"]) == 3:
            out["state_name"] = "delivered, seller unpaid"
    out["actions"] = allowed_actions(kind, row, a)
    return out


def allowed_actions(kind, row, a):
    state = int(row["state"])
    if kind == "cancel":
        return ["delivered", "redeliver"] if state in (2, 4) else []
    if state == 3:
        return ["settle"] if a is not None and a["sale"] == 0 and a["buyer_name"] else []
    acts = ["cancel"] if a is None or a["sale"] == 0 else []
    if state in (2, 4):
        acts.append("completed")
    return acts


def report(cur):
    out = {"purchase": [], "cancel": [], "anomalies": []}
    if has_table(cur, "ah_purchase_return"):
        q = ("SELECT r.*, UNIX_TIMESTAMP() AS now_ts FROM ah_purchase_return r LEFT JOIN auction_house a ON a.id=r.listing_id "
             "WHERE r.state<>3 OR (a.sale=0 AND a.buyer_name IS NOT NULL) ORDER BY r.listing_id")
        out["purchase"] = [describe(cur, "purchase", r) for r in rows(cur, q)]
        q = ("SELECT a.id, a.buyer_name FROM auction_house a LEFT JOIN ah_purchase_return r ON r.listing_id=a.id "
             "WHERE a.sale=0 AND a.buyer_name IS NOT NULL AND r.listing_id IS NULL")
        out["anomalies"] = [{"listing_id": r["id"], "problem": "reserved listing without an obligation"} for r in rows(cur, q)]
    if has_table(cur, "ah_cancel_return"):
        out["cancel"] = [describe(cur, "cancel", r) for r in
                         rows(cur, "SELECT *, UNIX_TIMESTAMP() AS now_ts FROM ah_cancel_return WHERE state<>3 ORDER BY listing_id")]
    return out


def preflight(cur):
    problems = []

    def need(table, columns, engine="InnoDB"):
        r = rows(cur, "SELECT engine e FROM information_schema.tables WHERE table_schema=DATABASE() AND table_name=%s", (table,))
        if not r:
            problems.append("missing table " + table)
            return
        if engine and r[0]["e"] != engine:
            problems.append("%s is %s, needs %s" % (table, r[0]["e"], engine))
        have = {x["c"] for x in rows(cur, "SELECT column_name c FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name=%s", (table,))}
        problems.extend("%s lacks column %s" % (table, c) for c in columns if c not in have)

    need("auction_house", ["id", "itemid", "stack", "seller", "price", "buyer_name", "sale", "sell_date", "date"])
    need("delivery_box", ["charid", "box", "slot", "itemid", "quantity"])
    need("ah_cancel_return", ["listing_id", "seller", "state", "claim_token", "claimed_at", "grant_slot", "updated_at"])
    need("ah_purchase_return", ["listing_id", "seller", "vendor", "price", "state", "open_buyer", "settled"])
    need("ah_purchase_abort", ["listing_id", "buyer", "aborted_at"])
    need("ah_recovery_audit", ["kind", "listing_id", "action", "operator"])
    if not rows(cur, "SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='ah_purchase_return' "
                     "AND column_name='open_buyer' AND non_unique=0"):
        problems.append("ah_purchase_return lacks the unique key on open_buyer")
    have = {r["n"] for r in rows(cur, "SELECT trigger_name n FROM information_schema.triggers WHERE trigger_schema=DATABASE()")}
    problems.extend("missing trigger " + t for t in ("auction_house_buy", "delivery_box_insert") if t not in have)
    if not has_table(cur, "ah_schema_version") or not rows(cur, "SELECT 1 FROM ah_schema_version WHERE component='ah_purchase' AND version=2"):
        problems.append("ah_schema_version does not say ah_purchase = 2")
    if not problems:
        # a ledger row for an id the table could hand out again (TRUNCATE, partial restore) would block that listing
        nxt = rows(cur, "SELECT auto_increment AS n FROM information_schema.tables WHERE table_schema=DATABASE() AND table_name='auction_house'")[0]["n"]
        top = rows(cur, "SELECT IFNULL(MAX(i),0) AS n FROM (SELECT MAX(listing_id) i FROM ah_purchase_return UNION ALL "
                        "SELECT MAX(listing_id) FROM ah_cancel_return) x")[0]["n"]
        if nxt and top >= nxt:
            problems.append("auction_house next id %d is not above the highest ledger id %d" % (nxt, top))
    return {"admitted": not problems, "problems": problems}


def resolve(db, cur, kind, lid, action, refund, apply, operator, reason):
    if (kind, action) not in {("purchase", "settle"), ("purchase", "completed"), ("purchase", "cancel"),
                              ("cancel", "delivered"), ("cancel", "redeliver")}:
        raise Refused("unknown action for this kind")
    if refund and (kind, action) != ("purchase", "cancel"):
        raise Refused("--refund only applies to purchase cancel")
    db.rollback()
    a = listing(cur, lid, lock=True)            # lock order used by the server: listing, then obligation
    row = obligation(cur, kind, lid, lock=True)
    if row is None:
        raise Refused("no %s obligation for listing %d" % (kind, lid))
    state, char = int(row["state"]), who(cur, int(row["seller"]))
    if action not in allowed_actions(kind, row, a):
        raise Refused("'%s' is not allowed in state %d with this listing" % (action, state))
    if state in (0, 1, 2, 4) and age_of(row) < MIN_AGE:
        raise Refused("changed %d s ago; a server operation may still be running (wait %d s)" % (age_of(row), MIN_AGE))
    if state in (0, 1, 2) and char["online"]:
        raise Refused("%s is online and the server may act on this row; have them log out first" % char["name"])

    steps = []
    price = int(row["price"])
    pay = kind == "purchase" and action in ("settle", "completed") and a is not None and a["sale"] == 0
    if kind == "purchase" and action == "completed":
        steps.append(("mark delivered", "UPDATE ah_purchase_return SET state=3, updated_at=UNIX_TIMESTAMP() WHERE listing_id=%s AND state=%s", (lid, state)))
    if pay:
        steps.append(("sell and pay seller %d gil (auction_house_buy trigger)" % price,
                      "UPDATE auction_house SET sale=%s, sell_date=UNIX_TIMESTAMP() WHERE id=%s AND sale=0 AND buyer_name IS NOT NULL", (price, lid)))
        steps.append(("mark the seller paid", "UPDATE ah_purchase_return SET settled=1 WHERE listing_id=%s AND state=3 AND settled=0", (lid,)))
    if kind == "purchase" and action == "cancel":
        steps.append(("record the cancelled purchase",
                      "INSERT INTO ah_purchase_abort (listing_id,buyer,vendor,itemid,stack,price,created_at,aborted_at) SELECT listing_id,seller,vendor,"
                      "itemid,stack,price,created_at,UNIX_TIMESTAMP() FROM ah_purchase_return WHERE listing_id=%s AND state=%s", (lid, state)))
        steps.append(("remove the obligation", "DELETE FROM ah_purchase_return WHERE listing_id=%s AND state=%s", (lid, state)))
        if a is not None:
            steps.append(("put the listing back on sale", "UPDATE auction_house SET buyer_name=NULL WHERE id=%s AND sale=0 AND buyer_name IS NOT NULL", (lid,)))
        if refund:
            if char["deleted"]:
                raise Refused("the buyer no longer exists; nothing to refund to")
            steps.append(("refund %d gil to %s's delivery box" % (price, char["name"]),
                          "INSERT INTO delivery_box (charid,charname,box,slot,itemid,itemsubid,quantity,senderid,sender) "
                          "VALUES (%s,%s,1,0,65535,0,%s,0,'AH-Jeuno')", (char["id"], char["name"], price)))
    if kind == "cancel":
        new = 3 if action == "delivered" else 0
        steps.append(("mark delivered" if new == 3 else "queue the return again",
                      "UPDATE ah_cancel_return SET state=%s, claim_token=NULL, claimed_at=NULL, grant_slot=NULL, updated_at=UNIX_TIMESTAMP() "
                      "WHERE listing_id=%s AND state=%s", (new, lid, state)))

    before = {k: (v if isinstance(v, (int, str, type(None))) else str(v)) for k, v in row.items() if k not in ("now_ts", "since_update")}
    result = {"current": describe(cur, kind, row), "changes": [s[0] for s in steps], "applied": False}
    if not apply:
        db.rollback()
        return result
    for label, sql, args in steps:
        cur.execute(sql, args)
        if cur.rowcount != 1:
            db.rollback()
            raise Refused("step '%s' changed %d rows; nothing was applied" % (label, cur.rowcount))
    cur.execute("INSERT INTO ah_recovery_audit (at,operator,reason,kind,listing_id,action,refund,before_row) "
                "VALUES (%s,%s,%s,%s,%s,%s,%s,%s)",
                (int(time.time()), operator, reason, kind, lid, action, price if refund else 0, json.dumps(before)))
    db.commit()
    result["applied"] = True
    return result


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--conf", default="conf/map_darkstar.conf")
    sub = p.add_subparsers(dest="command", required=True)
    for name in ("report", "preflight", "drain"):
        sub.add_parser(name)
    r = sub.add_parser("resolve")
    r.add_argument("kind", choices=["purchase", "cancel"])
    r.add_argument("listing_id", type=int)
    r.add_argument("action")
    r.add_argument("--refund", action="store_true")
    r.add_argument("--authorize", help="must repeat KIND:ID:ACTION (append :refund when refunding)")
    r.add_argument("--operator")
    r.add_argument("--reason")
    args = p.parse_args(argv)

    db = connect(args.conf)
    cur = db.cursor(dictionary=True, buffered=True)
    try:
        if args.command == "report":
            out, code = report(cur), 0
        elif args.command == "preflight":
            out = preflight(cur)
            code = 0 if out["admitted"] else 1
        elif args.command == "drain":
            rep = report(cur)
            n = len(rep["purchase"]) + len(rep["cancel"]) + len(rep["anomalies"])
            out, code = {"open_obligations": n, "safe_to_disable": n == 0}, 0 if n == 0 else 1
        else:
            apply = args.authorize is not None
            if apply:
                want = "%s:%d:%s%s" % (args.kind, args.listing_id, args.action, ":refund" if args.refund else "")
                if args.authorize != want or not args.operator or not args.reason:
                    raise Refused("to apply, pass --authorize %s with --operator and --reason" % want)
            out = resolve(db, cur, args.kind, args.listing_id, args.action, args.refund, apply, args.operator, args.reason)
            code = 0
    except Refused as e:
        db.rollback()
        out, code = {"refused": str(e)}, 2
    finally:
        db.rollback()
        cur.close()
        db.close()
    print(json.dumps(out, indent=1, default=str))
    return code


if __name__ == "__main__":
    sys.exit(main())
