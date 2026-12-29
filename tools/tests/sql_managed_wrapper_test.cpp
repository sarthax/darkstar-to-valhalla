// Wrapper-level tests: the real src/common/sql.cpp linked against a fake MySQL
// client (link-time seam, no production hooks). No server, no database.
#include "../../src/common/showmsg.h"
#include "../../src/common/sql.h"
#include "../../src/common/taskmgr.h"

#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

// ---------------------------------------------------------------- fake driver
namespace fake
{
    std::vector<std::string> calls;
    std::string failQuery;            // a query containing this text fails
    std::string failStore;            // store_result fails for this text
    std::string changeIdOnQuery;      // thread id changes while running it
    std::string autocommit = "1";
    int autocommitRows = 1;
    bool failConnect = false, failOptions = false, failPing = false;
    bool failCommit = false, failRollback = false, changeIdOnCommit = false, changeIdOnRollback = false;
    unsigned long nextThreadId = 100;
    unsigned long threadId = 0;
    unsigned int lastErrno = 0;
    int liveResults = 0;
    std::string lastQuery;
    bool failInit = false;
    std::vector<MYSQL*> owned;        // connector-allocated objects still open
    int ownedCloses = 0, embeddedCloses = 0;
    MYSQL* lastConn = nullptr;
    // Commit model: statements become durable only if the server commits.
    enum class Commit { Success, FailBeforeDurable, DurableThenLostAck };
    Commit commitMode = Commit::Success;
    std::vector<std::string> pending, durable;

    struct Result
    {
        std::string value;
        char* row[1];
        unsigned long lengths[1];
        int rows;
        int fetched;
    };

    void reset()
    {
        calls.clear();
        failQuery.clear();
        failStore.clear();
        changeIdOnQuery.clear();
        autocommit = "1";
        autocommitRows = 1;
        failConnect = failOptions = failPing = false;
        failCommit = failRollback = changeIdOnCommit = changeIdOnRollback = false;
        lastErrno = 0;
        failInit = false;
        commitMode = Commit::Success;
        pending.clear();
        durable.clear();
    }

    std::string joined()
    {
        std::string out;
        for (const auto& c : calls) out += (out.empty() ? "" : "|") + c;
        return out;
    }

    int count(const std::string& text)
    {
        int n = 0;
        for (const auto& c : calls) n += c.find(text) != std::string::npos;
        return n;
    }

    bool matches(const std::string& needle, const std::string& query)
    {
        return !needle.empty() && query.find(needle) != std::string::npos;
    }
}

#define LOG(x) fake::calls.push_back(x)

extern "C"
{
    MYSQL* STDCALL mysql_init(MYSQL* m)
    {
        LOG(m ? "init:embedded" : "init:null");
        if (fake::failInit) return NULL;
        if (m) return m;
        m = new MYSQL();
        fake::owned.push_back(m);
        return m;
    }
    int STDCALL mysql_options(MYSQL*, enum mysql_option o, const char* arg)
    {
        LOG("options:" + std::to_string((int)o) + "=" + std::to_string((int)*(const my_bool*)arg));
        return fake::failOptions ? 1 : 0;
    }
    MYSQL* STDCALL mysql_real_connect(MYSQL* m, const char*, const char*, const char*, const char*,
        unsigned int, const char*, unsigned long flags)
    {
        LOG("connect:flags=" + std::to_string(flags));
        fake::lastConn = m;
        if (fake::failConnect) return NULL;
        fake::threadId = ++fake::nextThreadId;
        return m;
    }
    unsigned long STDCALL mysql_thread_id(MYSQL*) { LOG("thread_id"); return fake::threadId; }
    int STDCALL mysql_real_query(MYSQL*, const char* q, unsigned int len)
    {
        fake::lastQuery.assign(q, len);
        LOG("query:" + fake::lastQuery);
        if (fake::matches(fake::changeIdOnQuery, fake::lastQuery)) fake::threadId = ++fake::nextThreadId;
        const bool fail = fake::matches(fake::failQuery, fake::lastQuery);
        fake::lastErrno = fail ? 2013 : 0;
        if (!fail && fake::lastQuery.compare(0, 6, "UPDATE") == 0) fake::pending.push_back(fake::lastQuery);
        return fail ? 1 : 0;
    }
    MYSQL_RES* STDCALL mysql_store_result(MYSQL*)
    {
        LOG("store_result");
        if (fake::matches(fake::failStore, fake::lastQuery)) { fake::lastErrno = 2013; return NULL; }
        if (fake::lastQuery.compare(0, 6, "SELECT") != 0) return NULL;
        auto* r = new fake::Result();
        const bool isAuto = fake::lastQuery.find("@@autocommit") != std::string::npos;
        r->value = isAuto ? fake::autocommit : "42";
        r->row[0] = &r->value[0];
        r->lengths[0] = (unsigned long)r->value.size();
        r->rows = isAuto ? fake::autocommitRows : 1;
        r->fetched = 0;
        ++fake::liveResults;
        return (MYSQL_RES*)r;
    }
    unsigned int STDCALL mysql_errno(MYSQL*) { return fake::lastErrno; }
    char* STDCALL mysql_error(MYSQL*) { static char text[] = "fake error"; return text; }
    void STDCALL mysql_free_result(MYSQL_RES* r) { LOG("free_result"); --fake::liveResults; delete (fake::Result*)r; }
    MYSQL_ROW STDCALL mysql_fetch_row(MYSQL_RES* r)
    {
        LOG("fetch_row");
        auto* f = (fake::Result*)r;
        return f->fetched++ < f->rows ? f->row : NULL;
    }
    unsigned long* STDCALL mysql_fetch_lengths(MYSQL_RES* r) { LOG("fetch_lengths"); return ((fake::Result*)r)->lengths; }
    my_ulonglong STDCALL mysql_num_rows(MYSQL_RES* r) { LOG("num_rows"); return ((fake::Result*)r)->rows; }
    unsigned int STDCALL mysql_num_fields(MYSQL_RES*) { LOG("num_fields"); return 1; }
    my_ulonglong STDCALL mysql_affected_rows(MYSQL*) { LOG("affected_rows"); return 3; }
    my_ulonglong STDCALL mysql_insert_id(MYSQL*) { LOG("insert_id"); return 9; }
    int STDCALL mysql_ping(MYSQL*) { LOG("ping"); return fake::failPing ? 1 : 0; }
    int STDCALL mysql_set_character_set(MYSQL*, const char*) { LOG("set_charset"); return 0; }
    my_bool STDCALL mysql_commit(MYSQL*)
    {
        LOG("commit");
        if (fake::changeIdOnCommit) fake::threadId = ++fake::nextThreadId;
        if (fake::failCommit) return 1;
        if (fake::commitMode != fake::Commit::FailBeforeDurable)
            fake::durable.insert(fake::durable.end(), fake::pending.begin(), fake::pending.end());
        fake::pending.clear();
        return fake::commitMode == fake::Commit::Success ? 0 : 1;
    }
    my_bool STDCALL mysql_rollback(MYSQL*)
    {
        LOG("rollback");
        if (fake::changeIdOnRollback) fake::threadId = ++fake::nextThreadId;
        return fake::failRollback ? 1 : 0;
    }
    my_bool STDCALL mysql_autocommit(MYSQL*, my_bool) { LOG("autocommit"); return 0; }
    unsigned long STDCALL mysql_real_escape_string(MYSQL*, char* to, const char* from, unsigned long len)
    {
        LOG("real_escape");
        memcpy(to, from, len);
        to[len] = '\0';
        return len;
    }
    unsigned long STDCALL mysql_escape_string(char* to, const char* from, unsigned long len)
    {
        LOG("escape");
        memcpy(to, from, len);
        to[len] = '\0';
        return len;
    }
    void STDCALL mysql_close(MYSQL* m)
    {
        LOG("close");
        fake::pending.clear();
        for (size_t i = 0; i < fake::owned.size(); ++i)
            if (fake::owned[i] == m)
            {
                fake::owned.erase(fake::owned.begin() + i);
                ++fake::ownedCloses;
                delete m;
                return;
            }
        ++fake::embeddedCloses;
    }
}

int32 _vShowMessage(MSGTYPE, const std::string&) { return 0; }

// ------------------------------------------------------------------- harness
static int g_checks = 0, g_failures = 0;
#define CHECK(c) do { ++g_checks; if (!(c)) { ++g_failures; \
    std::printf("FAIL line %d: %s\n    calls: %s\n", __LINE__, #c, fake::joined().c_str()); } } while (0)

static Sql_t* connected()
{
    Sql_t* sql = Sql_MallocManaged();
    Sql_Connect(sql, "u", "p", "h", 1, "d");
    fake::calls.clear();
    return sql;
}

static Sql_t* active(SqlOwner& owner)
{
    Sql_t* sql = connected();
    Sql_ManagedAcquire(sql, &owner);
    Sql_ManagedBegin(sql, owner);
    fake::calls.clear();
    return sql;
}

// Every legacy entry point, none of which may reach the driver.
static void legacyCallsAreInert(Sql_t* sql)
{
    char buf[64] = "x";
    char* data = nullptr;
    size_t len = 0;
    bool flag = true;
    fake::calls.clear();
    CHECK(Sql_QueryStr(sql, "DELETE FROM t") == SQL_ERROR);
    CHECK(Sql_Query(sql, "UPDATE t SET a=%u", 1) == SQL_ERROR);
    CHECK(Sql_Connect(sql, "u", "p", "h", 1, "d") == SQL_ERROR);
    CHECK(Sql_Ping(sql) == SQL_ERROR);
    CHECK(Sql_Keepalive(sql) == SQL_ERROR);
    CHECK(Sql_SetEncoding(sql, "utf8") == SQL_ERROR);
    CHECK(Sql_EscapeString(sql, buf, "a'b") == 0 && buf[0] == '\0');
    CHECK(Sql_AffectedRows(sql) == 0);
    CHECK(Sql_LastInsertId(sql) == 0);
    CHECK(Sql_NumColumns(sql) == 0);
    CHECK(Sql_NumRows(sql) == 0);
    CHECK(Sql_NextRow(sql) == SQL_ERROR);
    CHECK(Sql_GetData(sql, 0, &data, &len) == SQL_ERROR);
    CHECK(Sql_GetData(sql, 0) == NULL);
    CHECK(Sql_GetIntData(sql, 0) == 0);
    CHECK(Sql_GetUIntData(sql, 0) == 0);
    CHECK(Sql_GetFloatData(sql, 0) == 0);
    Sql_FreeResult(sql);
    uint32 timeout = 0;
    CHECK(Sql_GetTimeout(sql, &timeout) == SQL_ERROR);
    CHECK(Sql_GetColumnNames(sql, "t", buf, sizeof(buf), ',') == SQL_ERROR);
    CHECK(!Sql_SetAutoCommit(sql, false));
    CHECK(!Sql_TryGetAutoCommit(sql, &flag) && flag);
    CHECK(!Sql_GetAutoCommit(sql));
    CHECK(!Sql_TransactionStart(sql));
    CHECK(!Sql_TransactionCommit(sql));
    CHECK(!Sql_TransactionRollback(sql));
    CHECK(fake::calls.empty());
}

// Every managed operation with a capability that must be refused.
static void capabilityRefused(Sql_t* sql, const SqlOwner& bad)
{
    char buf[64] = "x";
    char* data = nullptr;
    size_t len = 0;
    uint64 big = 0;
    uint32 columnCount = 0;
    fake::calls.clear();
    CHECK(!Sql_ManagedBegin(sql, bad));
    CHECK(Sql_ManagedQueryStr(sql, bad, "DELETE FROM t") == SQL_ERROR);
    CHECK(!Sql_ManagedEscapeStringLen(sql, bad, buf, "a", 1, &len));
    CHECK(!Sql_ManagedAffectedRows(sql, bad, &big));
    CHECK(!Sql_ManagedLastInsertId(sql, bad, &big));
    CHECK(!Sql_ManagedNumRows(sql, bad, &big));
    CHECK(!Sql_ManagedNumColumns(sql, bad, &columnCount));
    CHECK(Sql_ManagedNextRow(sql, bad) == SQL_ERROR);
    CHECK(!Sql_ManagedGetData(sql, bad, 0, &data, &len));
    CHECK(!Sql_ManagedFreeResult(sql, bad));
    CHECK(Sql_ManagedCommit(sql, bad) == SqlCommitResult::NotAttempted);
    CHECK(!Sql_ManagedRollback(sql, bad));
    CHECK(!Sql_ManagedRelease(sql, bad));
    CHECK(!Sql_ManagedDiscard(sql, bad));
    CHECK(fake::calls.empty());
}

// --------------------------------------------------------------------- tests
static void testConnect()
{
    fake::reset();
    Sql_t* sql = Sql_MallocManaged();
    fake::calls.clear();
    CHECK(Sql_Connect(sql, "u", "p", "h", 1, "d") == SQL_SUCCESS);
    // reconnect disabled before connect; no multi-statement client flag
    CHECK(fake::joined() == "options:" + std::to_string((int)MYSQL_OPT_RECONNECT) + "=0|connect:flags=0|thread_id");
    fake::calls.clear();
    CHECK(Sql_Connect(sql, "u", "p", "h", 1, "d") == SQL_ERROR && fake::calls.empty());
    Sql_Free(sql);

    fake::reset();
    fake::failOptions = true;
    sql = Sql_MallocManaged();
    fake::calls.clear();
    CHECK(Sql_Connect(sql, "u", "p", "h", 1, "d") == SQL_ERROR && fake::count("connect") == 0);
    SqlOwner owner;
    CHECK(!Sql_ManagedAcquire(sql, &owner));
    Sql_Free(sql);

    fake::reset();
    fake::failConnect = true;
    sql = Sql_MallocManaged();
    CHECK(Sql_Connect(sql, "u", "p", "h", 1, "d") == SQL_ERROR);
    CHECK(!Sql_ManagedAcquire(sql, &owner));
    Sql_Free(sql);
}

static void testAllocationOwnership()
{
    fake::reset();
    fake::failInit = true;
    fake::calls.clear();
    CHECK(Sql_MallocManaged() == NULL);
    CHECK(fake::joined() == "init:null" && fake::owned.empty());

    fake::reset();
    Sql_t* managed = Sql_MallocManaged();
    CHECK(fake::joined() == "init:null" && fake::owned.size() == 1);
    CHECK(managed->conn == fake::owned[0] && managed->conn != &managed->handle);
    CHECK(Sql_Connect(managed, "u", "p", "h", 1, "d") == SQL_SUCCESS && fake::lastConn == managed->conn);
    int owned = fake::ownedCloses, embedded = fake::embeddedCloses;
    Sql_Free(managed);
    CHECK(fake::ownedCloses == owned + 1 && fake::embeddedCloses == embedded && fake::owned.empty());

    // never connected: still closed exactly once
    managed = Sql_MallocManaged();
    Sql_Free(managed);
    CHECK(fake::ownedCloses == owned + 2 && fake::owned.empty());

    fake::reset();
    Sql_t* plain = Sql_Malloc();
    CHECK(fake::joined() == "init:embedded" && plain->conn == &plain->handle && fake::owned.empty());
    CHECK(Sql_Connect(plain, "u", "p", "h", 1, "d") == SQL_SUCCESS && fake::lastConn == &plain->handle);
    Sql_Free(plain);
    CHECK(fake::embeddedCloses == embedded + 1 && fake::ownedCloses == owned + 2);
}

static void testCommitOutcomes()
{
    using Mode = fake::Commit;
    for (Mode mode : { Mode::Success, Mode::FailBeforeDurable, Mode::DurableThenLostAck })
    {
        fake::reset();
        SqlOwner owner;
        Sql_t* sql = active(owner);
        CHECK(Sql_ManagedQueryStr(sql, owner, "UPDATE t SET a=1") == SQL_SUCCESS);
        CHECK(fake::durable.empty());
        fake::commitMode = mode;
        const SqlCommitResult result = Sql_ManagedCommit(sql, owner);
        const size_t disposition = mode == Mode::FailBeforeDurable ? 0 : 1;
        CHECK(result == (mode == Mode::Success ? SqlCommitResult::Committed : SqlCommitResult::Unknown));
        CHECK(fake::durable.size() == disposition);
        CHECK(Sql_ManagedIsQuarantined(sql) == (mode != Mode::Success));
        capabilityRefused(sql, owner);
        CHECK(fake::count("commit") == 0);        // log was cleared: nothing retried
        Sql_Free(sql);

        fake::calls.clear();
        Sql_t* replacement = connected();
        SqlOwner next;
        CHECK(Sql_ManagedAcquire(replacement, &next) && Sql_ManagedBegin(replacement, next));
        capabilityRefused(replacement, owner);
        CHECK(Sql_ManagedRollback(replacement, next));
        CHECK(fake::count("UPDATE") == 0 && fake::count("commit") == 0);
        CHECK(fake::durable.size() == disposition);  // original disposition preserved
        Sql_Free(replacement);
    }
}

static void testHappyPathAndCallOrder()
{
    fake::reset();
    Sql_t* sql = connected();
    SqlOwner owner;
    CHECK(Sql_ManagedAcquire(sql, &owner) && fake::calls.empty());
    CHECK(Sql_ManagedBegin(sql, owner));
    CHECK(fake::joined() == "thread_id|query:SELECT @@autocommit;|store_result|num_rows|fetch_row|fetch_lengths|"
        "free_result|thread_id|query:START TRANSACTION;|store_result|thread_id");

    fake::calls.clear();
    CHECK(Sql_ManagedQueryStr(sql, owner, "SELECT a FROM t;") == SQL_SUCCESS);
    CHECK(fake::joined() == "thread_id|query:SELECT a FROM t;|store_result|thread_id");
    uint64 rows = 0;
    uint32 columns = 0;
    char* data = nullptr;
    size_t len = 0;
    CHECK(Sql_ManagedNumRows(sql, owner, &rows) && rows == 1);
    CHECK(Sql_ManagedNumColumns(sql, owner, &columns) && columns == 1);
    CHECK(Sql_ManagedNextRow(sql, owner) == SQL_SUCCESS);
    CHECK(Sql_ManagedGetData(sql, owner, 0, &data, &len) && std::string(data, len) == "42");
    CHECK(!Sql_ManagedGetData(sql, owner, 1, &data, &len));
    CHECK(Sql_ManagedNextRow(sql, owner) == SQL_NO_DATA);
    // Legacy calls cannot touch the owner's live result.
    legacyCallsAreInert(sql);
    CHECK(Sql_ManagedNumRows(sql, owner, &rows) && rows == 1);

    CHECK(Sql_ManagedQueryStr(sql, owner, "  update t SET a=1 WHERE b='COMMIT; DROP'") == SQL_SUCCESS);
    CHECK(Sql_ManagedAffectedRows(sql, owner, &rows) && rows == 3);
    CHECK(Sql_ManagedLastInsertId(sql, owner, &rows) && rows == 9);
    char buf[16];
    CHECK(Sql_ManagedEscapeStringLen(sql, owner, buf, "ab", 2, &len) && len == 2);
    CHECK(Sql_ManagedQueryStr(sql, owner, "SELECT a FROM t") == SQL_SUCCESS);
    fake::calls.clear();
    CHECK(Sql_ManagedCommit(sql, owner) == SqlCommitResult::Committed);
    CHECK(fake::joined() == "free_result|thread_id|commit|thread_id");
    capabilityRefused(sql, owner);            // spent capability

    SqlOwner next;
    CHECK(Sql_ManagedAcquire(sql, &next) && next.token != owner.token);
    CHECK(Sql_ManagedBegin(sql, next));
    fake::calls.clear();
    CHECK(Sql_ManagedRollback(sql, next));
    CHECK(fake::joined() == "thread_id|rollback|thread_id");
    CHECK(!Sql_ManagedIsQuarantined(sql));
    Sql_Free(sql);
}

static void testDisallowedStatements()
{
    fake::reset();
    SqlOwner owner;
    Sql_t* sql = active(owner);
    for (const char* q : { "COMMIT", "ROLLBACK", "BEGIN", "START TRANSACTION", "SET autocommit=1",
             "CREATE TABLE x(a int)", "ALTER TABLE t ADD b int", "DROP TABLE t", "TRUNCATE t",
             "RENAME TABLE t TO u", "LOCK TABLES t WRITE", "CALL p()", "SAVEPOINT s", "GRANT ALL ON x TO y",
             "/*x*/ COMMIT", "" })
        CHECK(Sql_ManagedQueryStr(sql, owner, q) == SQL_ERROR);
    CHECK(Sql_ManagedQueryStr(sql, owner, NULL) == SQL_ERROR);
    CHECK(fake::calls.empty());
    CHECK(!Sql_ManagedIsQuarantined(sql));
    CHECK(Sql_ManagedRollback(sql, owner));
    Sql_Free(sql);
}

static void testIndependentCallersAndBadCapabilities()
{
    fake::reset();
    SqlOwner otherOwner;
    Sql_t* other = active(otherOwner);
    Sql_t* sql = connected();

    SqlOwner missing;
    capabilityRefused(sql, missing);

    SqlOwner a, b;
    CHECK(Sql_ManagedAcquire(sql, &a));
    fake::calls.clear();
    CHECK(!Sql_ManagedAcquire(sql, &b) && !b.valid() && fake::calls.empty());
    // acquired but not begun
    CHECK(Sql_ManagedQueryStr(sql, a, "SELECT 1") == SQL_ERROR && fake::calls.empty());
    legacyCallsAreInert(sql);
    capabilityRefused(sql, b);
    CHECK(Sql_ManagedBegin(sql, a));
    fake::calls.clear();
    CHECK(!Sql_ManagedBegin(sql, a) && fake::calls.empty());
    CHECK(!Sql_ManagedRelease(sql, a) && fake::calls.empty());   // release is pre-begin only
    legacyCallsAreInert(sql);
    capabilityRefused(sql, missing);
    capabilityRefused(sql, otherOwner);        // capability for another handle
    SqlOwner forged = a;
    ++forged.token;
    capabilityRefused(sql, forged);
    forged = a;
    ++forged.generation;
    capabilityRefused(sql, forged);
    forged = a;
    forged.handle = &other->transaction;
    capabilityRefused(sql, forged);
    capabilityRefused(other, a);

    fake::calls.clear();
    Sql_Free(sql);                             // unrelated release of an owned handle
    CHECK(fake::calls.empty());
    CHECK(Sql_ManagedDiscard(sql, a) && fake::joined() == "close");
    CHECK(Sql_ManagedDiscard(other, otherOwner));
}

static void testReleaseBeforeBegin()
{
    fake::reset();
    Sql_t* sql = connected();
    SqlOwner a, b;
    CHECK(Sql_ManagedAcquire(sql, &a));
    CHECK(Sql_ManagedRelease(sql, a) && fake::calls.empty());
    capabilityRefused(sql, a);
    CHECK(Sql_ManagedAcquire(sql, &b) && Sql_ManagedBegin(sql, b));
    capabilityRefused(sql, a);
    CHECK(Sql_ManagedRollback(sql, b));
    Sql_Free(sql);
}

// After a failure: quarantined, inert, never healed, stale capability useless.
static void expectQuarantined(Sql_t* sql, const SqlOwner& old)
{
    CHECK(Sql_ManagedIsQuarantined(sql));
    CHECK(fake::liveResults == 0);
    SqlOwner fresh;
    fake::calls.clear();
    CHECK(!Sql_ManagedAcquire(sql, &fresh));
    CHECK(fake::calls.empty());
    legacyCallsAreInert(sql);
    capabilityRefused(sql, old);
    fake::calls.clear();
    Sql_Free(sql);
    CHECK(fake::joined() == "close");
}

static void testBeginFailures()
{
    struct Case { const char* autocommit; int rows; const char* failQuery; const char* failStore; const char* changeId; };
    const Case cases[] = {
        { "0", 1, "", "", "" },                  // unsuitable
        { "2", 1, "", "", "" },                  // unknown
        { "11", 1, "", "", "" },
        { "1", 0, "", "", "" },
        { "1", 1, "@@autocommit", "", "" },
        { "1", 1, "", "@@autocommit", "" },
        { "1", 1, "", "", "@@autocommit" },
        { "1", 1, "START TRANSACTION", "", "" },
        { "1", 1, "", "START TRANSACTION", "" },
        { "1", 1, "", "", "START TRANSACTION" },
    };
    for (const Case& c : cases)
    {
        fake::reset();
        Sql_t* sql = connected();
        SqlOwner owner;
        Sql_ManagedAcquire(sql, &owner);
        fake::autocommit = c.autocommit;
        fake::autocommitRows = c.rows;
        fake::failQuery = c.failQuery;
        fake::failStore = c.failStore;
        fake::changeIdOnQuery = c.changeId;
        CHECK(!Sql_ManagedBegin(sql, owner));
        CHECK(fake::count("START TRANSACTION") <= 1);
        if (std::string(c.changeId) == "@@autocommit")
            CHECK(fake::count("START TRANSACTION") == 0);
        CHECK(fake::count("autocommit=") == 0);  // session state is never changed
        expectQuarantined(sql, owner);
    }
}

static void testIdentityChangeBeforeUse()
{
    fake::reset();
    Sql_t* sql = connected();
    SqlOwner owner;
    Sql_ManagedAcquire(sql, &owner);
    fake::threadId = ++fake::nextThreadId;
    CHECK(!Sql_ManagedBegin(sql, owner) && fake::count("query:") == 0);
    expectQuarantined(sql, owner);

    fake::reset();
    sql = active(owner);
    fake::threadId = ++fake::nextThreadId;
    CHECK(Sql_ManagedQueryStr(sql, owner, "UPDATE t SET a=1") == SQL_ERROR && fake::count("query:") == 0);
    expectQuarantined(sql, owner);

    fake::reset();
    sql = active(owner);
    fake::threadId = ++fake::nextThreadId;
    CHECK(Sql_ManagedCommit(sql, owner) == SqlCommitResult::Unknown && fake::count("commit") == 0);
    expectQuarantined(sql, owner);

    fake::reset();
    sql = active(owner);
    fake::threadId = ++fake::nextThreadId;
    CHECK(!Sql_ManagedRollback(sql, owner) && fake::count("rollback") == 0);
    expectQuarantined(sql, owner);
}

static void testStatementFailuresNoReplay()
{
    for (int mode = 0; mode < 3; ++mode)
    {
        fake::reset();
        SqlOwner owner;
        Sql_t* sql = active(owner);
        CHECK(Sql_ManagedQueryStr(sql, owner, "SELECT a FROM t") == SQL_SUCCESS);
        (mode == 0 ? fake::failQuery : mode == 1 ? fake::failStore : fake::changeIdOnQuery) = "UPDATE";
        fake::calls.clear();
        CHECK(Sql_ManagedQueryStr(sql, owner, "UPDATE t SET a=1") == SQL_ERROR);
        CHECK(fake::count("query:UPDATE") == 1 && fake::count("commit") == 0 && fake::count("rollback") == 0);
        expectQuarantined(sql, owner);
    }
}

static void testCommitAndRollbackFailures()
{
    for (int mode = 0; mode < 2; ++mode)
    {
        fake::reset();
        SqlOwner owner;
        Sql_t* sql = active(owner);
        CHECK(Sql_ManagedQueryStr(sql, owner, "UPDATE t SET a=1") == SQL_SUCCESS);
        (mode == 0 ? fake::failCommit : fake::changeIdOnCommit) = true;
        fake::calls.clear();
        CHECK(Sql_ManagedCommit(sql, owner) == SqlCommitResult::Unknown);
        CHECK(fake::count("commit") == 1 && fake::count("query:") == 0 && fake::count("rollback") == 0);
        fake::calls.clear();
        CHECK(Sql_ManagedCommit(sql, owner) == SqlCommitResult::NotAttempted && fake::calls.empty());
        expectQuarantined(sql, owner);

        fake::reset();
        sql = active(owner);
        (mode == 0 ? fake::failRollback : fake::changeIdOnRollback) = true;
        CHECK(!Sql_ManagedRollback(sql, owner) && fake::count("rollback") == 1);
        expectQuarantined(sql, owner);
    }
}

static void testDiscardAndRecreate()
{
    fake::reset();
    SqlOwner stale;
    Sql_t* sql = active(stale);
    fake::failCommit = true;
    Sql_ManagedQueryStr(sql, stale, "UPDATE t SET a=1");
    CHECK(Sql_ManagedCommit(sql, stale) == SqlCommitResult::Unknown);
    Sql_Free(sql);

    fake::reset();
    Sql_t* replacement = connected();          // may reuse the same address
    CHECK(fake::count("query:") == 0);
    capabilityRefused(replacement, stale);
    SqlOwner owner;
    CHECK(Sql_ManagedAcquire(replacement, &owner) && owner.generation != stale.generation);
    capabilityRefused(replacement, stale);
    CHECK(Sql_ManagedBegin(replacement, owner));
    CHECK(fake::count("UPDATE") == 0);         // nothing replayed
    CHECK(Sql_ManagedCommit(replacement, owner) == SqlCommitResult::Committed);
    Sql_Free(replacement);
    CHECK(fake::liveResults == 0);
}

static void testUnmanagedUnchanged()
{
    fake::reset();
    Sql_t* sql = Sql_Malloc();
    fake::calls.clear();
    CHECK(Sql_Connect(sql, "u", "p", "h", 1, "d") == SQL_SUCCESS);
    CHECK(fake::joined() == "connect:flags=0");  // reconnect setting untouched
    fake::calls.clear();
    CHECK(Sql_Ping(sql) == SQL_SUCCESS);
    CHECK(Sql_SetEncoding(sql, "utf8") == SQL_SUCCESS);
    char buf[64];
    CHECK(Sql_EscapeString(sql, buf, "ab") == 2);
    CHECK(Sql_Query(sql, "SELECT %u", 7) == SQL_SUCCESS);
    CHECK(Sql_NumRows(sql) == 1 && Sql_NumColumns(sql) == 1);
    CHECK(Sql_NextRow(sql) == SQL_SUCCESS && Sql_GetUIntData(sql, 0) == 42 && Sql_GetIntData(sql, 0) == 42);
    CHECK(Sql_AffectedRows(sql) == 3 && Sql_LastInsertId(sql) == 9);
    CHECK(Sql_QueryStr(sql, "COMMIT") == SQL_SUCCESS);      // no statement filter
    CHECK(fake::liveResults == 0);
    CHECK(Sql_TransactionStart(sql) && Sql_TransactionCommit(sql) && Sql_TransactionRollback(sql));
    fake::calls.clear();
    CHECK(Sql_SetAutoCommit(sql, false) && fake::count("query:SET @@autocommit = 0") == 1);
    CHECK(Sql_Keepalive(sql) == 0);
    fake::failQuery = "SELECT";
    CHECK(Sql_QueryStr(sql, "SELECT 1") == SQL_ERROR);
    CHECK(Sql_QueryStr(sql, "DO 1") == SQL_SUCCESS);        // a failure does not quarantine
    CHECK(!Sql_ManagedIsQuarantined(sql));
    SqlOwner owner;
    fake::calls.clear();
    CHECK(!Sql_ManagedAcquire(sql, &owner));
    CHECK(!Sql_ManagedBegin(sql, owner) && !Sql_ManagedDiscard(sql, owner) && fake::calls.empty());
    fake::reset();
    CHECK(Sql_QueryStr(sql, "SELECT 1") == SQL_SUCCESS);
    fake::calls.clear();
    Sql_Free(sql);
    CHECK(fake::joined() == "close|free_result");           // original order
}

static void testTryGetAutoCommit()
{
    fake::reset();
    Sql_t* sql = Sql_Malloc();
    Sql_Connect(sql, "u", "p", "h", 1, "d");
    bool enabled = false;
    CHECK(Sql_TryGetAutoCommit(sql, &enabled) && enabled);
    CHECK(Sql_GetAutoCommit(sql));
    fake::autocommit = "0";
    CHECK(Sql_TryGetAutoCommit(sql, &enabled) && !enabled);
    CHECK(!Sql_GetAutoCommit(sql));
    enabled = true;
    fake::failQuery = "@@autocommit";
    CHECK(!Sql_TryGetAutoCommit(sql, &enabled) && enabled);  // error leaves it untouched
    fake::failQuery.clear();
    fake::autocommit = "7";
    CHECK(!Sql_TryGetAutoCommit(sql, &enabled) && enabled);
    fake::autocommit = "1";
    fake::autocommitRows = 0;
    CHECK(!Sql_TryGetAutoCommit(sql, &enabled) && enabled);
    CHECK(!Sql_TryGetAutoCommit(sql, NULL));
    CHECK(!Sql_TryGetAutoCommit(NULL, &enabled));
    Sql_Free(sql);
}

int main()
{
    testConnect();
    testAllocationOwnership();
    testCommitOutcomes();
    testHappyPathAndCallOrder();
    testDisallowedStatements();
    testIndependentCallersAndBadCapabilities();
    testReleaseBeforeBegin();
    testBeginFailures();
    testIdentityChangeBeforeUse();
    testStatementFailuresNoReplay();
    testCommitAndRollbackFailures();
    testDiscardAndRecreate();
    testUnmanagedUnchanged();
    testTryGetAutoCommit();
    CHECK(fake::owned.empty());
    std::printf("%s: %d checks, %d failures\n", g_failures ? "FAIL" : "PASS", g_checks, g_failures);
    return g_failures ? 1 : 0;
}
