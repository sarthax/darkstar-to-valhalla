// AH-TXN-1A live qualification: the real src/common/sql.cpp linked against the
// real x64 MariaDB client, talking to a disposable instance (via the fault-
// injecting proxy in sql_live_qual.py). Synthetic tables only.
// Usage: sql_live_qual_test <scenario> <port> <user> <password> <db>
// Output: "FACT key=value" lines; "SYNC name" lines wait for a line on stdin.
#include "../../src/common/showmsg.h"
#include "../../src/common/sql.h"
#include "../../src/common/taskmgr.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <string>

int32 _vShowMessage(MSGTYPE, const std::string&) { return 0; }
static const char *g_user, *g_pw, *g_db;
static unsigned g_port;

// Show helpers required by sql.cpp (showmsg.cpp is not linked).
static void fact(const char* k, const std::string& v)
{
    printf("FACT %s=%s\n", k, v.c_str());
    fflush(stdout);
}
static void factb(const char* k, bool v) { fact(k, v ? "true" : "false"); }
static void factn(const char* k, long long v) { fact(k, std::to_string(v)); }
static const char* commitName(SqlCommitResult r)
{
    return r == SqlCommitResult::Committed ? "Committed" : r == SqlCommitResult::NotAttempted ? "NotAttempted" : "Unknown";
}
static void sync(const char* name)
{
    printf("SYNC %s\n", name);
    fflush(stdout);
    std::string line;
    std::getline(std::cin, line);
}

static Sql_t* open_managed()
{
    Sql_t* s = Sql_MallocManaged();
    if (!s || Sql_Connect(s, g_user, g_pw, "127.0.0.1", (uint16)g_port, g_db) != SQL_SUCCESS)
    {
        fact("connect", "FAILED");
        exit(3);
    }
    return s;
}

// Single value of a one-row SELECT, or "<err>"/"<none>".
static std::string scalar(Sql_t* s, const SqlOwner& o, const char* q)
{
    if (Sql_ManagedQueryStr(s, o, q) != SQL_SUCCESS)
        return "<err>";
    std::string out = "<none>";
    if (Sql_ManagedNextRow(s, o) == SQL_SUCCESS)
    {
        char* b = nullptr;
        size_t n = 0;
        if (Sql_ManagedGetData(s, o, 0, &b, &n))
            out = b ? std::string(b, n) : "<null>";
    }
    Sql_ManagedFreeResult(s, o);
    return out;
}

static std::string fresh_scalar(const char* q)
{
    Sql_t* s = open_managed();
    SqlOwner o;
    std::string out = "<acquire-failed>";
    if (Sql_ManagedAcquire(s, &o) && Sql_ManagedBegin(s, o))
    {
        out = scalar(s, o, q);
        Sql_ManagedRollback(s, o);
    }
    Sql_Free(s);
    return out;
}

static SqlOwner begin_on(Sql_t* s)
{
    SqlOwner o;
    factb("acquire", Sql_ManagedAcquire(s, &o));
    factb("begin", Sql_ManagedBegin(s, o));
    return o;
}

static void s01_connect()
{
    Sql_t* s = open_managed();
    fact("connect", "ok");
    SqlOwner o = begin_on(s);
    fact("rows_seed", scalar(s, o, "SELECT COUNT(*) FROM t_main"));
    fact("autocommit_in_txn", scalar(s, o, "SELECT @@autocommit"));
    factb("rollback", Sql_ManagedRollback(s, o));
    factb("quarantined", Sql_ManagedIsQuarantined(s));
    Sql_Free(s); fact("free", "called");
}

static void s02_s04_s08_commit()
{
    Sql_t* s = open_managed();
    SqlOwner o = begin_on(s);
    factb("ins_main", Sql_ManagedQueryStr(s, o, "INSERT INTO t_main VALUES (3,300,'s02')") == SQL_SUCCESS);
    uint64 rows = 99;
    Sql_ManagedAffectedRows(s, o, &rows);
    factn("ins_affected", (long long)rows);
    factb("upd_main", Sql_ManagedQueryStr(s, o, "UPDATE t_main SET v=v+1 WHERE id=1") == SQL_SUCCESS);
    factb("ins_op", Sql_ManagedQueryStr(s, o, "INSERT INTO t_op VALUES ('op-s02','x')") == SQL_SUCCESS);
    fact("own_view_rows", scalar(s, o, "SELECT COUNT(*) FROM t_main"));
    sync("PRE_COMMIT");
    fact("commit", commitName(Sql_ManagedCommit(s, o)));
    factb("quarantined", Sql_ManagedIsQuarantined(s));
    sync("POST_COMMIT");
    // Same handle can run a second transaction after a confirmed commit.
    SqlOwner o2 = begin_on(s);
    fact("autocommit_second_txn", scalar(s, o2, "SELECT @@autocommit"));
    fact("second_txn_sees_commit", scalar(s, o2, "SELECT v FROM t_main WHERE id=1"));
    factb("rollback2", Sql_ManagedRollback(s, o2));
    // The first capability is stale after a commit.
    fact("stale_commit", commitName(Sql_ManagedCommit(s, o)));
    Sql_Free(s); fact("free", "called");
}

static void s03_rollback()
{
    Sql_t* s = open_managed();
    SqlOwner o = begin_on(s);
    Sql_ManagedQueryStr(s, o, "INSERT INTO t_main VALUES (4,400,'s03')");
    Sql_ManagedQueryStr(s, o, "UPDATE t_main SET v=999 WHERE id=2");
    Sql_ManagedQueryStr(s, o, "INSERT INTO t_op VALUES ('op-s03','x')");
    Sql_Free(s); // must be refused while the transaction is owned
    fact("usable_after_refused_free", scalar(s, o, "SELECT COUNT(*) FROM t_main"));
    sync("PRE_ROLLBACK");
    factb("rollback", Sql_ManagedRollback(s, o));
    factb("quarantined", Sql_ManagedIsQuarantined(s));
    sync("POST_ROLLBACK");
    Sql_Free(s); fact("free", "called");
}

static void s14_owner_discard()
{
    Sql_t* s = open_managed();
    SqlOwner o = begin_on(s);
    factb("ins", Sql_ManagedQueryStr(s, o, "INSERT INTO t_main VALUES (14,1400,'s14')") == SQL_SUCCESS);
    sync("PRE_DISCARD");
    factb("discard_active_owner", Sql_ManagedDiscard(s, o));
    sync("POST_DISCARD");
}

static void s05_unauthorized()
{
    Sql_t* s = open_managed();
    SqlOwner o = begin_on(s);
    SqlOwner forged = o;
    forged.token += 1;
    SqlOwner wronggen = o;
    wronggen.generation += 1;
    SqlOwner empty;
    SqlOwner other;
    factb("second_acquire_while_owned", Sql_ManagedAcquire(s, &other));
    for (int i = 0; i < 3; ++i)
    {
        const SqlOwner& w = i == 0 ? forged : i == 1 ? wronggen : empty;
        const std::string p = std::string("who") + std::to_string(i) + "_";
        factb((p + "query").c_str(), Sql_ManagedQueryStr(s, w, "DELETE FROM t_main") == SQL_SUCCESS);
        fact((p + "commit").c_str(), commitName(Sql_ManagedCommit(s, w)));
        factb((p + "rollback").c_str(), Sql_ManagedRollback(s, w));
        factb((p + "discard").c_str(), Sql_ManagedDiscard(s, w));
    }
    factb("quarantined_after_refusals", Sql_ManagedIsQuarantined(s));
    // Owner is unharmed and still active.
    fact("owner_still_works", scalar(s, o, "SELECT COUNT(*) FROM t_main"));
    // Statement allow-list and multi-statement text, against the live server.
    factb("multi_stmt_ok", Sql_ManagedQueryStr(s, o, "SELECT 1; DELETE FROM t_main") == SQL_SUCCESS);
    factb("quarantined_after_multi", Sql_ManagedIsQuarantined(s));
    Sql_Free(s);

    Sql_t* s2 = open_managed();
    SqlOwner o2 = begin_on(s2);
    factb("ddl_ok", Sql_ManagedQueryStr(s2, o2, "DROP TABLE t_op") == SQL_SUCCESS);
    factb("set_ok", Sql_ManagedQueryStr(s2, o2, "SET autocommit=0") == SQL_SUCCESS);
    factb("quarantined_after_ddl", Sql_ManagedIsQuarantined(s2));
    Sql_Free(s2);
}

static void s06_statement_failure()
{
    Sql_t* s = open_managed();
    SqlOwner o = begin_on(s);
    factb("first_ok", Sql_ManagedQueryStr(s, o, "INSERT INTO t_main VALUES (6,600,'s06')") == SQL_SUCCESS);
    factb("dup_ok", Sql_ManagedQueryStr(s, o, "INSERT INTO t_main VALUES (1,1,'dup')") == SQL_SUCCESS);
    factb("quarantined", Sql_ManagedIsQuarantined(s));
    sync("AFTER_STMT_FAILURE");
    factb("query_after", Sql_ManagedQueryStr(s, o, "SELECT 1") == SQL_SUCCESS);
    fact("commit_after", commitName(Sql_ManagedCommit(s, o)));
    factb("rollback_after", Sql_ManagedRollback(s, o));
    SqlOwner o2;
    factb("acquire_after", Sql_ManagedAcquire(s, &o2));
    Sql_Free(s); fact("free", "called");
}

static void s07_connection_loss()
{
    Sql_t* s = open_managed();
    SqlOwner o = begin_on(s);
    factb("ins", Sql_ManagedQueryStr(s, o, "INSERT INTO t_main VALUES (7,700,'s07')") == SQL_SUCCESS);
    sync("CUT");
    factb("query_after_cut", Sql_ManagedQueryStr(s, o, "SELECT COUNT(*) FROM t_main") == SQL_SUCCESS);
    factb("quarantined", Sql_ManagedIsQuarantined(s));
    factb("query_again", Sql_ManagedQueryStr(s, o, "INSERT INTO t_main VALUES (8,800,'s07b')") == SQL_SUCCESS);
    fact("commit_after_cut", commitName(Sql_ManagedCommit(s, o)));
    Sql_Free(s); fact("free", "called");
    fact("fresh_row7", fresh_scalar("SELECT COUNT(*) FROM t_main WHERE id IN (7,8)"));
}

// Fault is armed by the runner before launch (commit_drop_before / commit_lost_ack).
static void commit_with_fault(const char* op)
{
    Sql_t* s = open_managed();
    SqlOwner o = begin_on(s);
    factb("ins_main", Sql_ManagedQueryStr(s, o, (std::string("INSERT INTO t_main VALUES (") + (strcmp(op, "op-s09") == 0 ? "9,900" : "10,1000") + ",'" + op + "')").c_str()) == SQL_SUCCESS);
    factb("ins_op", Sql_ManagedQueryStr(s, o, (std::string("INSERT INTO t_op VALUES ('") + op + "','x')").c_str()) == SQL_SUCCESS);
    sync("PRE_COMMIT");
    fact("commit", commitName(Sql_ManagedCommit(s, o)));
    factb("quarantined", Sql_ManagedIsQuarantined(s));
    factb("query_after", Sql_ManagedQueryStr(s, o, "SELECT 1") == SQL_SUCCESS);
    fact("commit_again", commitName(Sql_ManagedCommit(s, o)));
    Sql_Free(s); fact("free", "called");
    // Reconciliation: fresh connection, durable operation identity.
    const std::string q = std::string("SELECT COUNT(*) FROM t_op WHERE op_id='") + op + "'";
    fact("reconcile_op_rows", fresh_scalar(q.c_str()));
    const std::string q2 = std::string("SELECT COUNT(*) FROM t_main WHERE tag='") + op + "'";
    fact("reconcile_main_rows", fresh_scalar(q2.c_str()));
}

static void s12_stale_capability()
{
    Sql_t* s = open_managed();
    SqlOwner a;
    factb("acquire_a", Sql_ManagedAcquire(s, &a));
    factb("release_a", Sql_ManagedRelease(s, a));
    SqlOwner b = begin_on(s);
    factb("a_begin", Sql_ManagedBegin(s, a));
    factb("a_query", Sql_ManagedQueryStr(s, a, "DELETE FROM t_main") == SQL_SUCCESS);
    fact("a_commit", commitName(Sql_ManagedCommit(s, a)));
    factb("a_rollback", Sql_ManagedRollback(s, a));
    factb("b_query", Sql_ManagedQueryStr(s, b, "INSERT INTO t_main VALUES (12,1200,'s12')") == SQL_SUCCESS);
    fact("b_commit", commitName(Sql_ManagedCommit(s, b)));
    // After completion, b is stale for a third owner's transaction.
    SqlOwner c = begin_on(s);
    factb("b_stale_query", Sql_ManagedQueryStr(s, b, "DELETE FROM t_main") == SQL_SUCCESS);
    fact("b_stale_commit", commitName(Sql_ManagedCommit(s, b)));
    factb("c_rollback", Sql_ManagedRollback(s, c));
    Sql_Free(s); fact("free", "called");
}

static void s13_autocommit_unmanaged()
{
    // Legacy, unmanaged handle: behaviour unchanged, autocommit on.
    Sql_t* u = Sql_Malloc();
    if (Sql_Connect(u, g_user, g_pw, "127.0.0.1", (uint16)g_port, g_db) != SQL_SUCCESS)
    {
        fact("connect", "FAILED");
        return;
    }
    factb("legacy_insert", Sql_QueryStr(u, "INSERT INTO t_op VALUES ('op-s13','legacy')") == SQL_SUCCESS);
    sync("LEGACY_INSERTED"); // observer must already see it (autocommit)
    factb("legacy_select", Sql_QueryStr(u, "SELECT @@autocommit") == SQL_SUCCESS);
    if (Sql_NextRow(u) == SQL_SUCCESS)
    {
        char* b = nullptr;
        Sql_GetData(u, 0, &b, nullptr);
        fact("legacy_autocommit", b ? b : "<null>");
    }
    Sql_FreeResult(u);
    // Managed ops on a managed handle do not disturb autocommit for a second
    // connection, and a legacy call on a managed handle is refused.
    Sql_t* m = open_managed();
    factb("legacy_on_managed", Sql_QueryStr(m, "SELECT 1") == SQL_SUCCESS);
    SqlOwner o = begin_on(m);
    factb("managed_ins", Sql_ManagedQueryStr(m, o, "INSERT INTO t_op VALUES ('op-s13m','m')") == SQL_SUCCESS);
    fact("commit", commitName(Sql_ManagedCommit(m, o)));
    factb("legacy_insert_after", Sql_QueryStr(u, "INSERT INTO t_op VALUES ('op-s13b','legacy')") == SQL_SUCCESS);
    sync("END");
    Sql_Free(u);
    SqlOwner o2 = begin_on(m);
    Sql_ManagedDiscard(m, o2);
}

int main(int argc, char** argv)
{
    if (argc != 6)
        return 2;
    const std::string sc = argv[1];
    g_port = (unsigned)atoi(argv[2]);
    g_user = argv[3];
    g_pw = argv[4];
    g_db = argv[5];
    if (sc == "s01") s01_connect();
    else if (sc == "s02") s02_s04_s08_commit();
    else if (sc == "s03") s03_rollback();
    else if (sc == "s05") s05_unauthorized();
    else if (sc == "s06") s06_statement_failure();
    else if (sc == "s07") s07_connection_loss();
    else if (sc == "s09") commit_with_fault("op-s09");
    else if (sc == "s10") commit_with_fault("op-s10");
    else if (sc == "s14") s14_owner_discard();
    else if (sc == "s12") s12_stale_capability();
    else if (sc == "s13") s13_autocommit_unmanaged();
    else return 2;
    printf("FACT done=1\n");
    return 0;
}
