"""AH-TXN-1A live qualification runner.

Starts a fault-injecting TCP proxy in front of a DISPOSABLE MariaDB instance,
runs sql_live_qual_test.exe scenarios through it, and independently verifies
the durable outcome with a separate client (mysql.connector, read-only user).
Synthetic tables only. Usage:
  py -3 sql_live_qual.py <exe> <db_port> <proxy_port> <password_file> <out_dir>
"""
import json
import os
import socket
import subprocess
import sys
import threading
import time

import mysql.connector

exe, DB_PORT, PROXY_PORT, pwfile, OUT = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4], sys.argv[5]
PW = open(pwfile).read().strip()
DB = "ahq_synth"
os.makedirs(OUT, exist_ok=True)


# ------------------------------------------------------------------ proxy
class Proxy:
    def __init__(self):
        self.lock = threading.Lock()
        self.conns = {}      # id -> (client_sock, server_sock)
        self.next_id = 1
        self.mode = None     # one-shot: 'drop_before' | 'lost_ack'
        self.log = []
        self.srv = socket.socket()
        self.srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self.srv.bind(("127.0.0.1", PROXY_PORT))
        self.srv.listen(16)
        threading.Thread(target=self.accept, daemon=True).start()

    def note(self, s):
        with self.lock:
            self.log.append("%.3f %s" % (time.time(), s))

    def accept(self):
        while True:
            try:
                c, _ = self.srv.accept()
            except OSError:
                return
            s = socket.create_connection(("127.0.0.1", DB_PORT))
            with self.lock:
                cid = self.next_id
                self.next_id += 1
                self.conns[cid] = (c, s)
            self.note("conn %d open" % cid)
            st = {"suppress": False}
            threading.Thread(target=self.c2s, args=(cid, c, s, st), daemon=True).start()
            threading.Thread(target=self.s2c, args=(cid, c, s, st), daemon=True).start()

    def close(self, cid, why):
        with self.lock:
            pair = self.conns.pop(cid, None)
        if pair:
            for x in pair:
                try:
                    x.shutdown(socket.SHUT_RDWR)
                except OSError:
                    pass
                x.close()
            self.note("conn %d closed (%s)" % (cid, why))

    def cut_all(self):
        with self.lock:
            ids = list(self.conns)
        self.note("CUT all connections")
        for i in ids:
            self.close(i, "cut")

    def c2s(self, cid, c, s, st):
        buf = b""
        try:
            while True:
                d = c.recv(65536)
                if not d:
                    break
                buf += d
                while len(buf) >= 4:
                    n = buf[0] | buf[1] << 8 | buf[2] << 16
                    if len(buf) < 4 + n:
                        break
                    pkt, buf = buf[: 4 + n], buf[4 + n:]
                    seq, payload = pkt[3], pkt[4:]
                    if seq == 0 and payload[:1] == b"\x03":
                        text = payload[1:].decode("utf8", "replace")
                        self.note("conn %d q: %s" % (cid, text))
                        if text.upper().startswith("COMMIT") and self.mode:
                            mode, self.mode = self.mode, None
                            if mode == "drop_before":
                                self.note("conn %d COMMIT dropped before forwarding" % cid)
                                self.close(cid, "fault drop_before")
                                return
                            st["suppress"] = True
                            self.note("conn %d COMMIT forwarded, ack will be suppressed" % cid)
                    elif seq == 0 and payload[:1] == b"\x01":
                        self.note("conn %d quit" % cid)
                    s.sendall(pkt)
        except OSError:
            pass
        self.close(cid, "client eof")

    def s2c(self, cid, c, s, st):
        try:
            while True:
                d = s.recv(65536)
                if not d:
                    break
                if st["suppress"]:
                    self.note("conn %d server reply suppressed (%d bytes)" % (cid, len(d)))
                    self.close(cid, "fault lost_ack")
                    return
                c.sendall(d)
        except OSError:
            pass
        self.close(cid, "server eof")


proxy = Proxy()


# ------------------------------------------------------------------ db helpers
def dbc(user):
    return mysql.connector.connect(host="127.0.0.1", port=DB_PORT, user=user, password=PW, database=DB, autocommit=True)


writer = dbc("ahq")
observer = dbc("ahq_obs")


def reset():
    cur = writer.cursor()
    cur.execute("DELETE FROM t_main WHERE id>2")
    cur.execute("UPDATE t_main SET v=100, tag='seed' WHERE id=1")
    cur.execute("UPDATE t_main SET v=200, tag='seed' WHERE id=2")
    cur.execute("DELETE FROM t_op")
    cur.close()


def snap():
    observer.rollback()
    c = observer.cursor()
    c.execute("SELECT id,v,tag FROM t_main ORDER BY id")
    m = [list(r) for r in c.fetchall()]
    c.execute("SELECT op_id,note FROM t_op ORDER BY op_id")
    o = [list(r) for r in c.fetchall()]
    c.close()
    return {"t_main": m, "t_op": o}


def row_locked(row_id):
    """True if a server-side transaction still holds the row (lock wait times out)."""
    w = mysql.connector.connect(host="127.0.0.1", port=DB_PORT, user="ahq", password=PW, database=DB, autocommit=False)
    try:
        c = w.cursor()
        c.execute("SET SESSION innodb_lock_wait_timeout=1")
        c.execute("SELECT id FROM t_main WHERE id=%d FOR UPDATE" % row_id)
        c.fetchall()
        return False
    except mysql.connector.Error:
        return True
    finally:
        w.close()


ids = lambda s: [r[0] for r in s["t_main"]]
ops = lambda s: [r[0] for r in s["t_op"]]
v = lambda s, i: next((r[1] for r in s["t_main"] if r[0] == i), None)

# ------------------------------------------------------------------ runner
results = []


def check(sc, name, ok, detail=""):
    results.append({"scenario": sc, "check": name, "pass": bool(ok), "detail": str(detail)})
    print("%s %s/%s %s" % ("PASS" if ok else "FAIL", sc, name, detail))


class Run:
    def __init__(self, sc, arm=None):
        self.sc, self.facts, self.syncs = sc, [], []
        proxy.mode = arm
        self.before = snap()
        self.logstart = len(proxy.log)
        self.p = subprocess.Popen([exe, sc, str(PROXY_PORT), "ahq", PW, DB], stdin=subprocess.PIPE,
                                  stdout=subprocess.PIPE, text=True, cwd=os.path.dirname(os.path.abspath(exe)))
        self.pending = None

    def next_sync(self):
        """Read until the next SYNC (returned) or exit (None)."""
        for line in self.p.stdout:
            line = line.strip()
            if line.startswith("FACT "):
                k, _, val = line[5:].partition("=")
                self.facts.append((k, val))
            elif line.startswith("SYNC "):
                return line[5:]
        return None

    def go(self):
        self.p.stdin.write("\n")
        self.p.stdin.flush()

    def finish(self):
        while self.next_sync() is not None:
            self.go()
        self.p.wait(timeout=60)
        self.after = snap()
        self.log = proxy.log[self.logstart:]
        return self

    def f(self, k, nth=0):
        vals = [x for kk, x in self.facts if kk == k]
        return vals[nth] if nth < len(vals) else "<missing>"


def expect(r, pairs):
    for k, want in pairs:
        nth = 0
        if isinstance(k, tuple):
            k, nth = k
        got = r.f(k, nth)
        check(r.sc, "fact:%s%s" % (k, "#%d" % nth if nth else ""), got == want, "got=%s want=%s" % (got, want))


evidence = {}


def record(r, extra=None):
    evidence[r.sc] = {"before": r.before, "after": r.after, "facts": r.facts, "proxy_log": r.log, "extra": extra or {}}
    check(r.sc, "exit_code_0", r.p.returncode == 0, r.p.returncode)


def n_stmt(r, prefix, start=0):
    return sum(1 for ln in r.log[start:] if " q: " in ln and ln.split(" q: ", 1)[1].upper().startswith(prefix))


# S01 connection/acquisition/admission
reset()
r = Run("s01").finish()
expect(r, [("connect", "ok"), ("acquire", "true"), ("begin", "true"), ("rows_seed", "2"), ("autocommit_in_txn", "1"),
           ("rollback", "true"), ("quarantined", "false")])
check("s01", "db_unchanged", r.before == r.after)
record(r)

# S02 multi-statement txn + S04 observer isolation + S08 confirmed commit
reset()
r = Run("s02")
assert r.next_sync() == "PRE_COMMIT"
pre = snap()
check("s02", "observer_no_uncommitted_rows", ids(pre) == [1, 2] and v(pre, 1) == 100 and ops(pre) == [], pre)
r.go()
assert r.next_sync() == "POST_COMMIT"
post = snap()
check("s02", "observer_sees_all_after_commit", ids(post) == [1, 2, 3] and v(post, 1) == 101 and ops(post) == ["op-s02"], post)
r.go()
r.finish()
expect(r, [("ins_main", "true"), ("ins_affected", "1"), ("upd_main", "true"), ("ins_op", "true"), ("own_view_rows", "3"),
           ("commit", "Committed"), ("quarantined", "false"), ("autocommit_second_txn", "1"),
           ("second_txn_sees_commit", "101"), ("rollback2", "true"), ("stale_commit", "NotAttempted")])
check("s02", "one_commit_statement", n_stmt(r, "COMMIT") == 1, n_stmt(r, "COMMIT"))
record(r, {"pre": pre, "post": post})

# S03 rollback leaves nothing durable
reset()
r = Run("s03")
assert r.next_sync() == "PRE_ROLLBACK"
pre = snap()
check("s03", "observer_clean_before_rollback", ids(pre) == [1, 2] and v(pre, 2) == 200 and ops(pre) == [], pre)
r.go()
assert r.next_sync() == "POST_ROLLBACK"
post = snap()
check("s03", "observer_clean_after_rollback", post == r.before, post)
r.go()
r.finish()
expect(r, [("rollback", "true"), ("quarantined", "false"), ("usable_after_refused_free", "3")])
check("s03", "no_commit_sent", n_stmt(r, "COMMIT") == 0)
check("s03", "db_identical_to_before", r.after == r.before)
record(r)

# S05 unauthorized owner refusal (+ allow-list / multi-statement against live server)
reset()
r = Run("s05").finish()
pairs = [("second_acquire_while_owned", "false"), ("quarantined_after_refusals", "false"), ("owner_still_works", "2"),
         ("multi_stmt_ok", "false"), ("quarantined_after_multi", "true"), ("ddl_ok", "false"), ("set_ok", "false")]
for i in range(3):
    pairs += [("who%d_query" % i, "false"), ("who%d_commit" % i, "NotAttempted"), ("who%d_rollback" % i, "false"), ("who%d_discard" % i, "false")]
expect(r, pairs)
check("s05", "db_unchanged", r.after == r.before)
check("s05", "no_delete_or_ddl_reached_server",
      n_stmt(r, "DELETE") == 0 and n_stmt(r, "DROP") == 0 and n_stmt(r, "SET") == 0,
      [ln for ln in r.log if " q: " in ln])
record(r)

# S14 active owner discard: server rolls the transaction back
reset()
r = Run("s14")
assert r.next_sync() == "PRE_DISCARD"
pre = snap()
held = row_locked(14)
check("s14", "observer_no_uncommitted_row", 14 not in ids(pre), pre)
r.go()
assert r.next_sync() == "POST_DISCARD"
time.sleep(0.3)
post = snap()
check("s14", "row_not_durable_after_discard", post == r.before, post)
check("s14", "server_lock_released_after_discard", not row_locked(14))
r.go()
r.finish()
expect(r, [("ins", "true"), ("discard_active_owner", "true")])
check("s14", "no_commit_sent", n_stmt(r, "COMMIT") == 0)
record(r, {"row_locked_before_discard": held})

# S06 statement failure -> permanent quarantine
reset()
r = Run("s06")
assert r.next_sync() == "AFTER_STMT_FAILURE"
mid = snap()
locked = row_locked(6)
check("s06", "observer_no_uncommitted_row", 6 not in ids(mid), mid)
r.go()
r.finish()
expect(r, [("first_ok", "true"), ("dup_ok", "false"), ("quarantined", "true"), ("query_after", "false"),
           ("commit_after", "NotAttempted"), ("rollback_after", "false"), ("acquire_after", "false")])
check("s06", "no_commit_sent", n_stmt(r, "COMMIT") == 0)
check("s06", "row_not_durable", r.after == r.before)
time.sleep(0.3)
check("s06", "server_txn_gone_after_discard", not row_locked(6))
record(r, {"server_txn_still_open_before_discard": locked})

# S07 connection loss in active txn: no reconnect, no replay
reset()
r = Run("s07")
assert r.next_sync() == "CUT"
proxy.cut_all()
cut_idx = len(proxy.log)
r.go()
r.finish()
expect(r, [("ins", "true"), ("query_after_cut", "false"), ("quarantined", "true"), ("query_again", "false"),
           ("fresh_row7", "0")])
check("s07", "commit_not_reported_committed", r.f("commit_after_cut") != "Committed", r.f("commit_after_cut"))
tail = r.log[cut_idx - r.logstart:] if cut_idx >= r.logstart else r.log
check("s07", "no_insert_or_commit_after_cut", n_stmt(r, "INSERT", cut_idx - r.logstart) == 0 and n_stmt(r, "COMMIT", cut_idx - r.logstart) == 0,
      [ln for ln in tail if " q: " in ln])
opens = [ln for ln in tail if "open" in ln]
check("s07", "only_new_connection_is_post_discard_reconcile", len(opens) == 1, opens)
check("s07", "row_not_durable", r.after == r.before)
record(r)

# S09 commit failure before the server executes it
reset()
r = Run("s09", arm="drop_before")
assert r.next_sync() == "PRE_COMMIT"
r.go()
r.finish()
expect(r, [("commit", "Unknown"), ("quarantined", "true"), ("query_after", "false"), ("commit_again", "NotAttempted"),
           ("reconcile_op_rows", "0"), ("reconcile_main_rows", "0")])
check("s09", "observer_confirms_not_durable", r.after == r.before, r.after)
check("s09", "commit_seen_once_never_replayed", n_stmt(r, "COMMIT") == 1, n_stmt(r, "COMMIT"))
record(r)

# S10 durable commit with suppressed acknowledgement + S11 reconciliation
reset()
r = Run("s10", arm="lost_ack")
assert r.next_sync() == "PRE_COMMIT"
r.go()
r.finish()
expect(r, [("commit", "Unknown"), ("quarantined", "true"), ("query_after", "false"), ("commit_again", "NotAttempted"),
           ("reconcile_op_rows", "1"), ("reconcile_main_rows", "1")])
check("s10", "observer_confirms_durable", ids(r.after) == [1, 2, 10] and ops(r.after) == ["op-s10"], r.after)
check("s10", "commit_forwarded_once_never_replayed", n_stmt(r, "COMMIT") == 1, n_stmt(r, "COMMIT"))
check("s10", "ack_was_suppressed", any("suppressed" in ln for ln in r.log))
record(r)

# S12 stale capability rejection
reset()
r = Run("s12").finish()
expect(r, [("acquire_a", "true"), ("release_a", "true"), (("acquire", 0), "true"), (("begin", 0), "true"), ("a_begin", "false"),
           ("a_query", "false"), ("a_commit", "NotAttempted"), ("a_rollback", "false"), ("b_query", "true"),
           ("b_commit", "Committed"), (("acquire", 1), "true"), (("begin", 1), "true"), ("b_stale_query", "false"),
           ("b_stale_commit", "NotAttempted"), ("c_rollback", "true")])
check("s12", "only_b_change_durable", ids(r.after) == [1, 2, 12] and ops(r.after) == [], r.after)
record(r)

# S13 autocommit preservation and unmanaged behaviour
reset()
r = Run("s13")
assert r.next_sync() == "LEGACY_INSERTED"
mid = snap()
check("s13", "legacy_autocommit_visible_immediately", ops(mid) == ["op-s13"], mid)
r.go()
assert r.next_sync() == "END"
end = snap()
check("s13", "managed_commit_and_legacy_autocommit_visible", ops(end) == ["op-s13", "op-s13b", "op-s13m"], end)
r.go()
r.finish()
expect(r, [("legacy_insert", "true"), ("legacy_select", "true"), ("legacy_autocommit", "1"), ("legacy_on_managed", "false"),
           ("managed_ins", "true"), ("commit", "Committed"), ("legacy_insert_after", "true")])
record(r)

reset()
proxy.srv.close()
summary = {"passed": sum(x["pass"] for x in results), "failed": sum(not x["pass"] for x in results), "total": len(results)}
json.dump({"summary": summary, "results": results, "evidence": evidence, "proxy_full_log": proxy.log},
          open(os.path.join(OUT, "live-results.json"), "w"), indent=1)
print("SUMMARY", summary)
sys.exit(1 if summary["failed"] else 0)
