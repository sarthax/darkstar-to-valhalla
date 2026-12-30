"""Loopback fake MariaDB server that drives sql_connector_probe.exe.

No database is involved. Usage: py -3 sql_connector_probe.py <probe.exe>
The probe needs libmariadb64.dll on PATH.
"""
import socket
import struct
import subprocess
import sys
import threading


def packet(seq, body):
    return struct.pack("<I", len(body))[:3] + bytes([seq]) + body


def read_packet(conn):
    head = b""
    while len(head) < 4:
        chunk = conn.recv(4 - len(head))
        if not chunk:
            return None
        head += chunk
    size = int.from_bytes(head[:3], "little")
    body = b""
    while len(body) < size:
        chunk = conn.recv(size - len(body))
        if not chunk:
            return None
        body += chunk
    return body


OK = b"\x00\x00\x00\x02\x00\x00\x00"


def serve(listener, log):
    while True:
        try:
            conn, _ = listener.accept()
        except OSError:
            return
        log.append({"thread_id": 100 + len(log), "client_flags": None})
        entry = log[-1]
        with conn:
            conn.settimeout(5)
            # capabilities: long password, connect-with-db, protocol 41,
            # transactions, secure connection; upper word: multi-statements
            greeting = (b"\x0a" + b"5.5.5-fake\x00" + struct.pack("<I", entry["thread_id"]) +
                        b"abcdefgh\x00" + struct.pack("<H", 0xA209) + b"\x08" +
                        struct.pack("<H", 0x0002) + struct.pack("<H", 0x0001) +  # CLIENT_MULTI_STATEMENTS
                         b"\x00" + b"\x00" * 10 +
                        b"ijklmnopqrst\x00")
            try:
                conn.sendall(packet(0, greeting))
                login = read_packet(conn)
                if login is None:
                    continue
                entry["client_flags"] = int.from_bytes(login[:4], "little")
                conn.sendall(packet(2, OK))
                while True:
                    command = read_packet(conn)
                    if command is None or command[0] == 0x01:
                        break
                    conn.sendall(packet(1, OK))
                    if b"DROP_AFTER_REPLY" in command:
                        break
            except OSError:
                pass


def main():
    probe = sys.argv[1]
    failures = []
    # The last case is a positive control: it asks for multi-statements, proving
    # the server's advertisement is negotiable and the check can see it.
    cases = [(r, m, 0) for r in (1, 0) for m in ("query", "ping")] + [(0, "query", 0x10000)]
    for reconnect, mode, requested in cases:
        listener = socket.socket()
        listener.bind(("127.0.0.1", 0))
        listener.listen(4)
        log = []
        threading.Thread(target=serve, args=(listener, log), daemon=True).start()
        run = subprocess.run([probe, str(listener.getsockname()[1]), str(reconnect), mode, str(requested)],
                             capture_output=True, text=True, timeout=30)
        listener.close()
        out = dict(line.split("=", 1) for line in run.stdout.split() if "=" in line)
        flags = [entry["client_flags"] for entry in log]
        multi = [None if f is None else bool(f & 0x10000) for f in flags]
        print(f"== reconnect={reconnect} mode={mode} requested_flags={requested} exit={run.returncode} "
              f"server_connections={len(log)} multi_statements={multi}")
        print(run.stdout.strip())
        after = "ok" if reconnect else "failed"
        expected = {"first_query": "ok", "after_drop_0": after, "after_drop_1": after,
                    "thread_id_first": "100", "thread_id_last": "101" if reconnect else "100"}
        connections = 2 if reconnect else 1
        wrong = {k: out.get(k) for k, v in expected.items() if out.get(k) != v}
        if (run.returncode or len(log) != connections or wrong or
                multi != [bool(requested)] * connections):
            failures.append((reconnect, mode, requested, run.returncode, len(log), multi, wrong))
    print("PROBE", "FAIL " + repr(failures) if failures else "PASS")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
