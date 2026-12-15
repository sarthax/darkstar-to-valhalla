// AH-TXN-1B focused offline tests: the REAL src/map/utils/ah_cancel_repository.cpp
// on top of the REAL managed wrapper src/common/sql.cpp (AH-TXN-1A), linked against a
// fake MariaDB client (link-time seam). The fake models a tiny server for exactly the
// statements the repository emits: row locks, transactions, durable vs lost commits.
// It proves the repository's logic, NOT real InnoDB behaviour. No database, no server.
#include "../../../src/common/showmsg.h"
#include "../../../src/common/sql.h"
#include "../../../src/common/taskmgr.h"
#include "../../../src/map/utils/ah_cancel_repository.h"

#include <cstdio>
#include <cstring>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <vector>

// ------------------------------------------------------------------ fake server
namespace fake
{
    struct Listing { uint32 seller, item, stack, price, sale, date; uint32 buyer = 0; };
    struct Ent { uint32 seller, item, stack, price, listedAt, state; };
    struct Tables { std::map<uint32, Listing> ah; std::map<uint32, Ent> ent; };

    struct Op { bool isEnt; bool del; uint32 key; Listing l; Ent e; };
    struct Session
    {
        unsigned long id = 0;
        bool dead = false, inTxn = false, pending = false, closed = false;
        std::vector<Op> ops;
        uint64_t affected = 0;
    };

    enum class Commit { Success, FailBeforeDurable, DurableLostAck, PendingInFlight };
    struct Fault { std::string match; int skip; bool kill; };

    Tables committed;
    std::vector<std::unique_ptr<Session>> sessions;
    std::map<MYSQL*, Session*> byHandle;
    std::map<std::pair<int, uint32>, Session*> lockOwner;
    std::vector<MYSQL*> owned;
    std::vector<std::string> stmts, calls;
    std::vector<Fault> faults;
    std::map<std::string, int> forceAffected; // statement prefix -> rows
    Commit commitMode = Commit::Success;
    bool failConnect = false, failRollback = false;
    int connects = 0, closes = 0, liveResults = 0, forbidden = 0, badStmt = 0, commits = 0;
    unsigned long nextId = 100;
    unsigned int lastErrno = 0;
    // schema admission configuration
    std::vector<std::vector<std::string>> infoTables, infoKey, infoColsAh, infoColsEnt;
    bool failInfo = false;

    struct Result { std::vector<std::vector<std::string>> rows; size_t cols = 0; size_t pos = 0; std::vector<char*> ptrs; std::vector<unsigned long> lens; };
    std::unique_ptr<Result> staged;

    void seed()
    {
        committed = Tables();
        committed.ah[100] = { 1, 4096, 0, 5000, 0, 111 };
        committed.ah[101] = { 1, 4096, 0, 5000, 0, 112 }; // identical tuple, different listing
        committed.ah[102] = { 2, 8192, 1, 777, 0, 113 };
        committed.ah[103] = { 1, 5, 0, 10, 1, 114 };      // already sold
        committed.ah[104] = { 1, 4096, 0, 0, 0, 115, 1 }; // sold at price 0: sale stays 0 but a buyer is set
        infoTables = { { "auction_house", "InnoDB" }, { "ah_cancel_return", "InnoDB" } };
        infoKey = { { "auction_house", "id" }, { "ah_cancel_return", "listing_id" } };
        infoColsAh = { {"id"}, {"seller"}, {"itemid"}, {"stack"}, {"price"}, {"sale"}, {"date"}, {"buyer_name"} };
        infoColsEnt = { {"listing_id"}, {"seller"}, {"itemid"}, {"stack"}, {"price"}, {"listed_at"}, {"state"}, {"created_at"} };
    }
    void reset()
    {
        seed();
        sessions.clear(); byHandle.clear(); lockOwner.clear(); stmts.clear(); calls.clear(); faults.clear(); forceAffected.clear();
        for (MYSQL* m : owned) delete m;
        owned.clear();
        commitMode = Commit::Success;
        failConnect = failRollback = failInfo = false;
        connects = closes = liveResults = forbidden = badStmt = commits = 0;
        lastErrno = 0; staged.reset();
    }

    Tables view(const Session* s)
    {
        Tables t = committed;
        for (const Op& o : s->ops)
        {
            if (o.isEnt) { if (o.del) t.ent.erase(o.key); else t.ent[o.key] = o.e; }
            else { if (o.del) t.ah.erase(o.key); else t.ah[o.key] = o.l; }
        }
        return t;
    }
    void apply(Session* s) { Tables t = view(s); committed = t; s->ops.clear(); }
    void release(Session* s)
    {
        for (auto it = lockOwner.begin(); it != lockOwner.end();) it = (it->second == s) ? lockOwner.erase(it) : std::next(it);
    }
    bool lock(Session* s, int table, uint32 key)
    {
        auto it = lockOwner.find({ table, key });
        if (it != lockOwner.end() && it->second != s) return false;
        lockOwner[{ table, key }] = s;
        return true;
    }
    void killSession(Session* s) { s->dead = true; s->ops.clear(); s->inTxn = false; release(s); }

    // Pending commit settles later (the "old session" finally finishes).
    void settle(bool doCommit)
    {
        for (auto& s : sessions)
            if (s->pending)
            {
                if (doCommit) apply(s.get()); else s->ops.clear();
                release(s.get());
                s->pending = false;
            }
    }

    enum class Purchase { Blocked, Claimed, Gone };
    Purchase externalPurchase(uint32 id)
    {
        auto it = lockOwner.find({ 0, id });
        if (it != lockOwner.end()) return Purchase::Blocked;
        auto row = committed.ah.find(id);
        if (row == committed.ah.end() || row->second.sale != 0) return Purchase::Gone;
        row->second.sale = 1;
        return Purchase::Claimed;
    }

    bool starts(const std::string& q, const char* p) { return q.compare(0, strlen(p), p) == 0; }
    uint32 numAfter(const std::string& q, const char* key)
    {
        const size_t at = q.find(key);
        return at == std::string::npos ? 0 : (uint32)strtoul(q.c_str() + at + strlen(key), nullptr, 10);
    }
    std::unique_ptr<Result> make(size_t cols, std::vector<std::vector<std::string>> rows)
    {
        auto r = std::make_unique<Result>();
        r->cols = cols; r->rows = std::move(rows);
        return r;
    }
    std::string n(uint32 v) { return std::to_string(v); }
}

#define LOG(x) fake::calls.push_back(x)

extern "C"
{
    MYSQL* STDCALL mysql_init(MYSQL* m)
    {
        if (m) return m;
        m = new MYSQL();
        fake::owned.push_back(m);
        return m;
    }
    int STDCALL mysql_options(MYSQL*, enum mysql_option, const char*) { return 0; }
    MYSQL* STDCALL mysql_real_connect(MYSQL* m, const char*, const char*, const char*, const char*, unsigned int, const char*, unsigned long)
    {
        LOG("connect");
        if (fake::failConnect) return NULL;
        ++fake::connects;
        auto s = std::make_unique<fake::Session>();
        s->id = ++fake::nextId;
        fake::byHandle[m] = s.get();
        fake::sessions.push_back(std::move(s));
        return m;
    }
    unsigned long STDCALL mysql_thread_id(MYSQL* m) { return fake::byHandle.count(m) ? fake::byHandle[m]->id : 0; }

    int STDCALL mysql_real_query(MYSQL* m, const char* qs, unsigned int len)
    {
        using namespace fake;
        const std::string q(qs, len);
        stmts.push_back(q);
        staged.reset();
        lastErrno = 0;
        Session* s = byHandle[m];
        if (q.find("char_inventory") != std::string::npos || q.find("delivery_box") != std::string::npos || q.find("char_vars") != std::string::npos)
            ++forbidden;
        if (s->dead) { lastErrno = 2006; return 1; }
        for (size_t i = 0; i < faults.size(); ++i)
            if (q.find(faults[i].match) != std::string::npos)
            {
                if (faults[i].skip-- > 0) continue;
                const bool kill = faults[i].kill;
                faults.erase(faults.begin() + i);
                if (kill) killSession(s);
                lastErrno = kill ? 2013 : 1213;
                return 1;
            }
        auto forced = [&](const char* prefix, uint64_t natural) -> uint64_t {
            auto it = forceAffected.find(prefix);
            return it == forceAffected.end() ? natural : (uint64_t)it->second;
        };
        if (q.find("@@autocommit") != std::string::npos) { staged = make(1, { { "1" } }); return 0; }
        if (starts(q, "START TRANSACTION")) { s->inTxn = true; s->ops.clear(); return 0; }
        if (starts(q, "SELECT listing_id, seller, itemid, stack, price FROM ah_cancel_return"))
        {
            const uint32 id = numAfter(q, "listing_id = ");
            if (!lock(s, 1, id)) { lastErrno = 1205; return 1; }
            Tables t = view(s);
            std::vector<std::vector<std::string>> rows;
            if (t.ent.count(id)) { const Ent& e = t.ent[id]; rows.push_back({ n(id), n(e.seller), n(e.item), n(e.stack), n(e.price) }); }
            staged = make(5, rows);
            return 0;
        }
        if (starts(q, "SELECT id, seller, itemid, stack, price, IF(buyer_name IS NULL, sale, GREATEST(sale, 1)), date FROM auction_house"))
        {
            const uint32 id = numAfter(q, "id = ");
            if (!lock(s, 0, id)) { lastErrno = 1205; return 1; }
            Tables t = view(s);
            std::vector<std::vector<std::string>> rows;
            if (t.ah.count(id)) { const Listing& l = t.ah[id]; rows.push_back({ n(id), n(l.seller), n(l.item), n(l.stack), n(l.price), n(l.buyer ? (l.sale > 1 ? l.sale : 1) : l.sale), n(l.date) }); }
            staged = make(7, rows);
            return 0;
        }
        if (starts(q, "INSERT INTO ah_cancel_return"))
        {
            unsigned a[6] = {};
            if (sscanf(q.c_str(), "INSERT INTO ah_cancel_return (listing_id, seller, itemid, stack, price, listed_at, state, created_at) VALUES (%u, %u, %u, %u, %u, %u, 0, UNIX_TIMESTAMP())",
                       &a[0], &a[1], &a[2], &a[3], &a[4], &a[5]) != 6) { ++badStmt; lastErrno = 1064; return 1; }
            if (!lock(s, 1, a[0])) { lastErrno = 1205; return 1; }
            if (view(s).ent.count(a[0])) { lastErrno = 1062; return 1; }
            Op o{}; o.isEnt = true; o.key = a[0]; o.e = { a[1], a[2], a[3], a[4], a[5], 0 };
            s->ops.push_back(o);
            s->affected = forced("INSERT", 1);
            return 0;
        }
        if (starts(q, "DELETE FROM auction_house"))
        {
            unsigned a[5] = {};
            if (sscanf(q.c_str(), "DELETE FROM auction_house WHERE id = %u AND seller = %u AND sale = 0 AND buyer_name IS NULL AND itemid = %u AND stack = %u AND price = %u LIMIT 1",
                       &a[0], &a[1], &a[2], &a[3], &a[4]) != 5) { ++badStmt; lastErrno = 1064; return 1; }
            if (!lock(s, 0, a[0])) { lastErrno = 1205; return 1; }
            Tables t = view(s);
            uint64_t rows = 0;
            auto it = t.ah.find(a[0]);
            if (it != t.ah.end() && it->second.seller == a[1] && it->second.sale == 0 && it->second.buyer == 0 && it->second.item == a[2] && it->second.stack == a[3] && it->second.price == a[4])
            {
                Op o{}; o.isEnt = false; o.del = true; o.key = a[0];
                s->ops.push_back(o);
                rows = 1;
            }
            s->affected = forced("DELETE", rows);
            return 0;
        }
        if (starts(q, "SELECT table_name, engine FROM information_schema.tables")) { if (failInfo) { lastErrno = 1; return 1; } staged = make(2, infoTables); return 0; }
        if (q.find("information_schema.key_column_usage") != std::string::npos)
        {
            std::vector<std::vector<std::string>> rows;
            if (q.find("SELECT table_name, column_name") == 0) rows = infoKey;
            else for (const auto& k : infoKey) if (k[0] == "ah_cancel_return") rows.push_back({ k[1] });
            staged = make(q.find("SELECT table_name, column_name") == 0 ? 2 : 1, rows);
            return 0;
        }
        if (starts(q, "SELECT column_name FROM information_schema.columns"))
        {
            staged = make(1, q.find("'auction_house'") != std::string::npos ? infoColsAh : infoColsEnt);
            return 0;
        }
        ++badStmt;
        lastErrno = 1064;
        return 1;
    }
    MYSQL_RES* STDCALL mysql_store_result(MYSQL*)
    {
        if (!fake::staged) return NULL;
        auto* r = fake::staged.release();
        for (auto& row : r->rows)
            for (auto& v : row) { r->ptrs.push_back(&v[0]); r->lens.push_back((unsigned long)v.size()); }
        ++fake::liveResults;
        return (MYSQL_RES*)r;
    }
    unsigned int STDCALL mysql_errno(MYSQL*) { return fake::lastErrno; }
    char* STDCALL mysql_error(MYSQL*) { static char t[] = "fake error"; return t; }
    void STDCALL mysql_free_result(MYSQL_RES* r) { --fake::liveResults; delete (fake::Result*)r; }
    MYSQL_ROW STDCALL mysql_fetch_row(MYSQL_RES* p)
    {
        auto* r = (fake::Result*)p;
        if (r->pos >= r->rows.size()) return NULL;
        return &r->ptrs[(r->pos++) * r->cols];
    }
    unsigned long* STDCALL mysql_fetch_lengths(MYSQL_RES* p)
    {
        auto* r = (fake::Result*)p;
        return &r->lens[(r->pos - 1) * r->cols];
    }
    my_ulonglong STDCALL mysql_num_rows(MYSQL_RES* p) { return ((fake::Result*)p)->rows.size(); }
    unsigned int STDCALL mysql_num_fields(MYSQL_RES* p) { return (unsigned int)((fake::Result*)p)->cols; }
    my_ulonglong STDCALL mysql_affected_rows(MYSQL* m) { return fake::byHandle[m]->affected; }
    my_ulonglong STDCALL mysql_insert_id(MYSQL*) { return 0; }
    int STDCALL mysql_ping(MYSQL*) { return 0; }
    int STDCALL mysql_set_character_set(MYSQL*, const char*) { return 0; }
    my_bool STDCALL mysql_commit(MYSQL* m)
    {
        using namespace fake;
        ++commits;
        LOG("commit");
        Session* s = byHandle[m];
        if (s->dead) return 1;
        switch (commitMode)
        {
        case Commit::Success: apply(s); release(s); s->inTxn = false; return 0;
        case Commit::FailBeforeDurable: killSession(s); return 1;
        case Commit::DurableLostAck: apply(s); release(s); s->dead = true; s->inTxn = false; return 1;
        case Commit::PendingInFlight: s->pending = true; s->dead = true; return 1; // ops and locks stay until settle()
        }
        return 1;
    }
    my_bool STDCALL mysql_rollback(MYSQL* m)
    {
        LOG("rollback");
        fake::Session* s = fake::byHandle[m];
        if (fake::failRollback) return 1;
        s->ops.clear(); fake::release(s); s->inTxn = false;
        return 0;
    }
    my_bool STDCALL mysql_autocommit(MYSQL*, my_bool) { return 0; }
    unsigned long STDCALL mysql_real_escape_string(MYSQL*, char* to, const char* from, unsigned long len) { memcpy(to, from, len); to[len] = 0; return len; }
    unsigned long STDCALL mysql_escape_string(char* to, const char* from, unsigned long len) { memcpy(to, from, len); to[len] = 0; return len; }
    void STDCALL mysql_close(MYSQL* m)
    {
        using namespace fake;
        LOG("close");
        ++closes;
        auto it = byHandle.find(m);
        if (it != byHandle.end())
        {
            Session* s = it->second;
            s->closed = true;
            if (!s->pending) { s->ops.clear(); release(s); } // server rolls back on disconnect
            byHandle.erase(it);
        }
        for (size_t i = 0; i < owned.size(); ++i)
            if (owned[i] == m) { owned.erase(owned.begin() + i); delete m; return; }
    }
}

int32 _vShowMessage(MSGTYPE, const std::string&) { return 0; }

// ------------------------------------------------------------------ harness
static int g_checks = 0, g_failures = 0;
#define CHECK(c) do { ++g_checks; if (!(c)) { ++g_failures; printf("FAIL %s:%d  %s\n", __FILE__, __LINE__, #c); } } while (0)

using namespace ah_cancel;

static Sql_t* newHandle()
{
    Sql_t* h = Sql_MallocManaged();
    if (h && Sql_Connect(h, "u", "p", "h", 1, "d") != SQL_SUCCESS) { Sql_Free(h); return nullptr; }
    return h;
}
static Repository makeRepo() { return Repository(newHandle); }
static Request rq(uint32 id) { const auto& l = fake::committed.ah.count(id) ? fake::committed.ah[id] : fake::Listing{ 1, 4096, 0, 5000, 0, 0 }; return { id, l.seller, (uint16)l.item, (uint8)l.stack, l.price }; }
static Request standard(uint32 id) { return rq(id); }

static int countStmt(const char* prefix)
{
    int c = 0;
    for (const auto& s : fake::stmts) c += s.compare(0, strlen(prefix), prefix) == 0;
    return c;
}
// listing XOR obligation for every listing that existed unsold at the start
static bool invariantHolds()
{
    const uint32 ids[] = { 100, 101, 102 };
    for (uint32 id : ids)
    {
        const bool row = fake::committed.ah.count(id) && fake::committed.ah[id].sale == 0;
        const bool ent = fake::committed.ent.count(id) != 0;
        if (row == ent) return false;
    }
    return true;
}
static bool clean() { return fake::owned.empty() && fake::liveResults == 0 && fake::forbidden == 0 && fake::badStmt == 0; }
static bool untouched() { return fake::committed.ent.empty() && fake::committed.ah.size() == 5; }

static void testCommit()
{
    fake::reset();
    Repository repo = makeRepo();
    const Result r = repo.cancel(standard(100));
    CHECK(r.outcome == Outcome::Committed && r.reason == Reason::None && !r.reconciled);
    CHECK(!fake::committed.ah.count(100) && fake::committed.ent.count(100));
    const auto& e = fake::committed.ent[100];
    CHECK(e.seller == 1 && e.item == 4096 && e.stack == 0 && e.price == 5000 && e.listedAt == 111 && e.state == 0);
    CHECK(fake::committed.ah.count(101) && fake::committed.ah.count(102)); // others untouched
    CHECK(invariantHolds() && clean());
    CHECK(fake::closes == 1 && fake::connects == 1 && fake::commits == 1);
    CHECK(countStmt("INSERT") == 1 && countStmt("DELETE") == 1);
}

static void testRefusals()
{
    struct Case { const char* name; Request req; Reason reason; };
    fake::reset();
    Repository repo = makeRepo();
    Request wrongSeller = rq(100); wrongSeller.sellerId = 2;
    Request wrongItem = rq(100); wrongItem.itemId = 1;
    Request wrongStack = rq(100); wrongStack.stack = 1;
    Request wrongPrice = rq(100); wrongPrice.price = 4999;
    const Case cases[] = {
        { "wrong seller", wrongSeller, Reason::WrongSeller },
        { "stale item", wrongItem, Reason::TupleMismatch },
        { "stale stack", wrongStack, Reason::TupleMismatch },
        { "stale price", wrongPrice, Reason::TupleMismatch },
        { "sold listing", rq(103), Reason::Sold },
        { "sold at price zero (buyer set, sale 0)", rq(104), Reason::Sold },
        { "missing id", { 999, 1, 4096, 0, 5000 }, Reason::NotFound },
    };
    for (const Case& c : cases)
    {
        const Result r = repo.cancel(c.req);
        CHECK(r.outcome == Outcome::NoChange && r.reason == c.reason);
        CHECK(untouched() && clean());
    }
    CHECK(countStmt("INSERT") == 0 && countStmt("DELETE") == 0);
    CHECK(fake::connects == fake::closes && fake::connects == 7);
}

static void testDuplicateTuplesAndRepeat()
{
    fake::reset();
    Repository repo = makeRepo();
    CHECK(repo.cancel(standard(100)).outcome == Outcome::Committed);
    CHECK(fake::committed.ah.count(101) && !fake::committed.ent.count(101)); // identical tuple, other listing intact
    // second cancel of the same id: idempotent, changes nothing
    const size_t before = fake::stmts.size();
    const Result again = repo.cancel(standard(100));
    CHECK(again.outcome == Outcome::AlreadyCancelled);
    bool wrote = false;
    for (size_t i = before; i < fake::stmts.size(); ++i) wrote |= fake::stmts[i].compare(0, 6, "INSERT") == 0 || fake::stmts[i].compare(0, 6, "DELETE") == 0;
    CHECK(!wrote && fake::committed.ent.size() == 1);
    // same id, different seller or tuple: identity conflict, refused
    Request other = standard(100); other.sellerId = 2;
    CHECK(repo.cancel(other).reason == Reason::IdentityConflict);
    Request staleTuple = standard(100); staleTuple.price = 1;
    CHECK(repo.cancel(staleTuple).reason == Reason::IdentityConflict);
    CHECK(invariantHolds() && clean());
}

static void testInconsistentQuarantine()
{
    fake::reset();
    Repository repo = makeRepo();
    fake::committed.ent[102] = { 2, 8192, 1, 777, 113, 0 }; // obligation AND listing both present
    const Result r = repo.cancel(standard(102));
    CHECK(r.outcome == Outcome::Inconsistent && repo.quarantined(102));
    const size_t calls = fake::stmts.size();
    CHECK(repo.cancel(standard(102)).reason == Reason::PriorInconsistent);
    CHECK(repo.reconcile(standard(102)).reason == Reason::PriorInconsistent);
    CHECK(fake::stmts.size() == calls); // quarantined: no database traffic at all
    CHECK(fake::committed.ah.count(102) && fake::committed.ent.count(102)); // nothing "repaired"
    CHECK(clean());
}

static void testRowCountMismatch()
{
    fake::reset();
    Repository repo = makeRepo();
    fake::forceAffected["DELETE"] = 0;
    Result r = repo.cancel(standard(100));
    CHECK(r.outcome == Outcome::NoChange && r.reason == Reason::RowCountMismatch);
    CHECK(untouched() && clean() && fake::commits == 0);
    fake::reset();
    fake::forceAffected["INSERT"] = 2;
    r = repo.cancel(standard(100));
    CHECK(r.outcome == Outcome::NoChange && r.reason == Reason::RowCountMismatch);
    CHECK(untouched() && clean() && countStmt("DELETE") == 0);
}

static void testStatementFailures()
{
    const char* failing[] = { "SELECT listing_id", "SELECT id, seller", "INSERT INTO ah_cancel_return", "DELETE FROM auction_house" };
    for (const char* f : failing)
    {
        fake::reset();
        Repository repo = makeRepo();
        fake::faults.push_back({ f, 0, false });
        const Result r = repo.cancel(standard(100));
        CHECK(r.outcome == Outcome::NoChange && r.reason == Reason::StatementFailed);
        CHECK(untouched() && clean() && fake::commits == 0 && fake::connects == 1 && fake::closes == 1);
        // lock released on free: the next attempt succeeds as a NEW operation
        CHECK(!repo.unresolved(100) && repo.cancel(standard(100)).outcome == Outcome::Committed);
        CHECK(invariantHolds());
    }
}

static void testRollbackFailureAndBegin()
{
    fake::reset();
    Repository repo = makeRepo();
    fake::failRollback = true;
    Request wrong = standard(100); wrong.sellerId = 2;
    const Result r = repo.cancel(wrong);
    CHECK(r.outcome == Outcome::NoChange && r.reason == Reason::WrongSeller); // refusal stands; session still freed
    CHECK(untouched() && clean());

    fake::reset();
    Repository r2 = makeRepo();
    fake::faults.push_back({ "SELECT @@autocommit", 0, false });
    CHECK(r2.cancel(standard(100)).reason == Reason::TransactionUnavailable);
    CHECK(untouched() && clean() && countStmt("INSERT") == 0);

    fake::reset();
    Repository r3 = makeRepo();
    fake::failConnect = true;
    CHECK(r3.cancel(standard(100)).reason == Reason::TransactionUnavailable);
    CHECK(untouched() && clean());
    Repository r4{ HandleFactory() };
    CHECK(r4.cancel(standard(100)).reason == Reason::TransactionUnavailable);
}

static void testCommitFailedBeforeDurable()
{
    fake::reset();
    Repository repo = makeRepo();
    fake::commitMode = fake::Commit::FailBeforeDurable;
    const size_t callsBefore = fake::calls.size();
    const Result r = repo.cancel(standard(100));
    CHECK(r.outcome == Outcome::NoChange && r.reason == Reason::NotCommitted && r.reconciled);
    CHECK(untouched() && invariantHolds() && !repo.unresolved(100) && clean());
    CHECK(fake::commits == 1 && fake::connects == 2 && fake::closes == 2); // old handle freed, one fresh session
    // order: old handle closed BEFORE the fresh session connected
    int closeAt = -1, connectAt = -1;
    for (size_t i = callsBefore; i < fake::calls.size(); ++i)
    {
        if (fake::calls[i] == "close" && closeAt < 0) closeAt = (int)i;
        if (fake::calls[i] == "connect" && connectAt < 0) connectAt = (int)i;
        if (fake::calls[i] == "connect") connectAt = (int)i;
    }
    CHECK(closeAt >= 0 && closeAt < connectAt);
    CHECK(countStmt("INSERT") == 1 && countStmt("DELETE") == 1); // no automatic replay
    // absence was proven (locks acquired); a caller-initiated NEW attempt is allowed
    fake::commitMode = fake::Commit::Success;
    CHECK(repo.cancel(standard(100)).outcome == Outcome::Committed && invariantHolds());
}

static void testDurableLostAck()
{
    fake::reset();
    Repository repo = makeRepo();
    fake::commitMode = fake::Commit::DurableLostAck;
    const Result r = repo.cancel(standard(100));
    CHECK(r.outcome == Outcome::Committed && r.reconciled);
    CHECK(!fake::committed.ah.count(100) && fake::committed.ent.count(100) && invariantHolds());
    CHECK(!repo.unresolved(100) && clean());
    CHECK(countStmt("INSERT") == 1 && countStmt("DELETE") == 1 && fake::commits == 1); // never replayed
    CHECK(repo.cancel(standard(100)).outcome == Outcome::AlreadyCancelled);
}

static void testPendingOldSession()
{
    for (int variant = 0; variant < 2; ++variant)
    {
        fake::reset();
        Repository repo = makeRepo();
        fake::commitMode = fake::Commit::PendingInFlight;
        Result r = repo.cancel(standard(100));
        CHECK(r.outcome == Outcome::Unknown && r.reason == Reason::ReconcileBlocked && r.reconciled);
        CHECK(repo.unresolved(100) && clean());
        CHECK(fake::committed.ah.count(100) && !fake::committed.ent.count(100)); // not durable yet
        // absence alone is NOT permission to retry while the old session may still commit
        const size_t traffic = fake::stmts.size();
        CHECK(repo.cancel(standard(100)).reason == Reason::PriorOutcomeUnresolved);
        CHECK(fake::stmts.size() == traffic && countStmt("INSERT") == 1);
        // a stale view must not be mistaken for an answer
        CHECK(repo.reconcile(standard(100)).outcome == Outcome::Unknown);
        fake::commitMode = fake::Commit::Success;
        fake::settle(variant == 0);
        r = repo.reconcile(standard(100));
        if (variant == 0)
        {
            CHECK(r.outcome == Outcome::Committed && r.reconciled);
            CHECK(!fake::committed.ah.count(100) && fake::committed.ent.count(100));
        }
        else
        {
            CHECK(r.outcome == Outcome::NoChange && r.reason == Reason::NotCommitted);
            CHECK(untouched());
            CHECK(repo.cancel(standard(100)).outcome == Outcome::Committed); // explicit new attempt
        }
        CHECK(!repo.unresolved(100) && invariantHolds() && clean());
    }
}

static void testConnectionLoss()
{
    fake::reset();
    Repository repo = makeRepo();
    fake::faults.push_back({ "INSERT INTO ah_cancel_return", 0, true }); // connection dies at the insert
    Result r = repo.cancel(standard(100));
    CHECK(r.outcome == Outcome::NoChange && r.reason == Reason::StatementFailed);
    CHECK(untouched() && clean() && fake::commits == 0 && fake::connects == 1); // no reconnect, no replay
    CHECK(countStmt("INSERT") == 1);

    fake::reset();
    Repository r2 = makeRepo();
    fake::faults.push_back({ "DELETE FROM auction_house", 0, true });
    r = r2.cancel(standard(100));
    CHECK(r.outcome == Outcome::NoChange && untouched() && clean()); // insert rolled back with the session
    CHECK(countStmt("INSERT") == 1 && countStmt("DELETE") == 1 && fake::connects == 1);
}

static void testPurchaseArbitration()
{
    fake::reset();
    Repository repo = makeRepo();
    // purchase wins first: cancel sees sale != 0 and refuses
    CHECK(fake::externalPurchase(100) == fake::Purchase::Claimed);
    CHECK(repo.cancel(standard(100)).reason == Reason::Sold && fake::committed.ah[100].sale == 1); // listing stays, now sold
    CHECK(fake::committed.ent.empty() && clean());
    // cancel holds the row lock: a concurrent purchase cannot slip in until commit
    fake::reset();
    Repository r2 = makeRepo();
    fake::commitMode = fake::Commit::PendingInFlight;
    r2.cancel(standard(101));
    CHECK(fake::externalPurchase(101) == fake::Purchase::Blocked); // old session still holds the lock
    fake::settle(true);
    CHECK(fake::externalPurchase(101) == fake::Purchase::Gone);    // listing was cancelled, nothing to buy
    CHECK(fake::committed.ent.count(101) && !fake::committed.ah.count(101));
}

static void testNoGameplaySideEffects()
{
    fake::reset();
    Repository repo = makeRepo();
    repo.cancel(standard(100));
    repo.cancel(standard(103));
    repo.cancel({ 999, 1, 1, 0, 1 });
    fake::commitMode = fake::Commit::DurableLostAck;
    repo.cancel(standard(101));
    fake::commitMode = fake::Commit::FailBeforeDurable;
    repo.cancel(standard(102));
    CHECK(fake::forbidden == 0 && fake::badStmt == 0); // never touched inventory/gil/delivery/char_vars
    for (const auto& s : fake::stmts)
        CHECK(s.find("auction_house") != std::string::npos || s.find("ah_cancel_return") != std::string::npos ||
              s.find("@@autocommit") != std::string::npos || s.find("START TRANSACTION") != std::string::npos);
    CHECK(clean());
}

static void testAdmission()
{
    fake::reset();
    Repository repo = makeRepo();
    CHECK(repo.admitSchema().ok && clean());
    fake::infoTables[0][1] = "MyISAM";
    AdmissionResult a = repo.admitSchema();
    CHECK(!a.ok && a.detail.find("auction_house") != std::string::npos);
    fake::seed(); fake::infoTables[1][1] = "MyISAM";
    CHECK(!repo.admitSchema().ok);
    fake::seed(); fake::infoTables.pop_back();
    CHECK(!repo.admitSchema().ok); // entitlement table missing
    fake::seed(); fake::infoKey = { { "auction_house", "id" }, { "ah_cancel_return", "seller" } };
    CHECK(!repo.admitSchema().ok);
    fake::seed(); fake::infoKey = { { "auction_house", "id" }, { "ah_cancel_return", "listing_id" }, { "ah_cancel_return", "seller" } };
    CHECK(!repo.admitSchema().ok);
    fake::seed(); fake::infoColsEnt.pop_back();
    CHECK(!repo.admitSchema().ok);
    fake::seed(); fake::infoColsAh.erase(fake::infoColsAh.begin() + 5);
    CHECK(!repo.admitSchema().ok);
    fake::seed(); fake::failInfo = true;
    CHECK(!repo.admitSchema().ok);
    CHECK(fake::owned.empty() && fake::liveResults == 0 && fake::forbidden == 0);
    CHECK(countStmt("INSERT") == 0 && countStmt("DELETE") == 0 && countStmt("UPDATE") == 0);
}


// ---- review findings (regression) -------------------------------------------------
static bool noMutationAttempted() { return countStmt("INSERT") == 0 && countStmt("DELETE") == 0 && fake::commits == 0; }

// Finding 1: cancel() must run schema admission before it mutates anything.
static void testAdmissionEnforcedBeforeMutation()
{
    struct Break { const char* name; void (*apply)(); };
    const Break breaks[] = {
        { "auction_house MyISAM", [] { fake::infoTables[0][1] = "MyISAM"; } },
        { "entitlement MyISAM", [] { fake::infoTables[1][1] = "MyISAM"; } },
        { "entitlement table missing", [] { fake::infoTables.pop_back(); } },
        { "auction_house has no primary key", [] { fake::infoKey = { { "ah_cancel_return", "listing_id" } }; } },
        { "auction_house composite key", [] { fake::infoKey = { { "auction_house", "id" }, { "auction_house", "seller" }, { "ah_cancel_return", "listing_id" } }; } },
        { "auction_house key is not id", [] { fake::infoKey = { { "auction_house", "seller" }, { "ah_cancel_return", "listing_id" } }; } },
        { "entitlement key is not listing_id", [] { fake::infoKey = { { "auction_house", "id" }, { "ah_cancel_return", "seller" } }; } },
        { "entitlement has no primary key", [] { fake::infoKey = { { "auction_house", "id" } }; } },
        { "entitlement column missing", [] { fake::infoColsEnt.pop_back(); } },
        { "admission query fails", [] { fake::failInfo = true; } },
    };
    for (const Break& b : breaks)
    {
        fake::reset();
        b.apply();
        Repository repo = makeRepo();
        const Result r = repo.cancel(standard(100));
        CHECK(r.outcome == Outcome::NoChange && r.reason == Reason::SchemaNotAdmitted);
        CHECK(noMutationAttempted() && untouched() && clean());
        CHECK(fake::connects == fake::closes);
    }
    // and a healthy schema still commits through the same path
    fake::reset();
    Repository ok = makeRepo();
    CHECK(ok.cancel(standard(100)).outcome == Outcome::Committed && invariantHolds() && clean());
}

// Finding 2: an unresolved operation keeps its original request identity.
static void testUnresolvedKeepsOriginalIdentity()
{
    fake::reset();
    Repository repo = makeRepo();
    fake::commitMode = fake::Commit::PendingInFlight;
    CHECK(repo.cancel(standard(100)).outcome == Outcome::Unknown && repo.unresolved(100));
    fake::commitMode = fake::Commit::Success;
    fake::settle(false); // old session finally rolled back
    Request wrongSeller = standard(100); wrongSeller.sellerId = 2;
    Request wrongPrice = standard(100); wrongPrice.price = 1;
    Request wrongItem = standard(100); wrongItem.itemId = 9;
    for (const Request& bad : { wrongSeller, wrongPrice, wrongItem })
    {
        const size_t traffic = fake::stmts.size();
        const Result r = repo.reconcile(bad);
        CHECK(r.outcome == Outcome::Unknown && r.reason == Reason::RequestMismatch);
        CHECK(repo.unresolved(100));                 // guard NOT cleared
        CHECK(fake::stmts.size() == traffic);        // refused before any database traffic
        CHECK(repo.cancel(bad).reason == Reason::PriorOutcomeUnresolved);
    }
    // only the original identity can resolve it
    const Result r = repo.reconcile(standard(100));
    CHECK(r.outcome == Outcome::NoChange && r.reason == Reason::NotCommitted && !repo.unresolved(100));
    CHECK(repo.cancel(standard(100)).outcome == Outcome::Committed && invariantHolds() && clean());
}

// Finding 3: a failed reconciliation after a restart (new Repository) must keep the block.
static void testBlockSurvivesRecreationWhenReconcileFails()
{
    fake::reset();
    {
        Repository before = makeRepo();
        fake::commitMode = fake::Commit::PendingInFlight;
        CHECK(before.cancel(standard(100)).outcome == Outcome::Unknown);
    } // process "restarts": all in-memory guards are gone
    fake::commitMode = fake::Commit::Success;
    Repository after = makeRepo();
    CHECK(!after.unresolved(100));
    const Result blocked = after.reconcile(standard(100)); // old session still in flight
    CHECK(blocked.outcome == Outcome::Unknown && blocked.reason == Reason::ReconcileBlocked);
    CHECK(after.unresolved(100));                          // block re-established
    const size_t traffic = fake::stmts.size();
    CHECK(after.cancel(standard(100)).reason == Reason::PriorOutcomeUnresolved);
    CHECK(fake::stmts.size() == traffic && countStmt("INSERT") == 1);
    // reconciliation that cannot even open a session also keeps the block
    fake::failConnect = true;
    CHECK(after.reconcile(standard(100)).reason == Reason::ReconcileBlocked && after.unresolved(100));
    fake::failConnect = false;
    // a mismatching request cannot clear the recreated guard either
    Request other = standard(100); other.sellerId = 2;
    fake::settle(true);
    CHECK(after.reconcile(other).reason == Reason::RequestMismatch && after.unresolved(100));
    const Result done = after.reconcile(standard(100));
    CHECK(done.outcome == Outcome::Committed && !after.unresolved(100) && invariantHolds() && clean());
    // a fresh repository whose reconcile is definitive leaves no guard behind
    fake::reset();
    Repository clean1 = makeRepo();
    CHECK(clean1.reconcile(standard(101)).reason == Reason::NotCommitted && !clean1.unresolved(101));
}

// Reconciliation enforces schema admission; a failure never clears or skips a guard.
static void testReconcileEnforcesAdmission()
{
    fake::reset();
    Repository repo = makeRepo();
    fake::commitMode = fake::Commit::PendingInFlight;
    CHECK(repo.cancel(standard(100)).outcome == Outcome::Unknown && repo.unresolved(100));
    fake::commitMode = fake::Commit::Success;
    fake::settle(true); // the old commit did land
    const int lockingReads = countStmt("SELECT listing_id");
    fake::infoTables[0][1] = "MyISAM"; // schema becomes unsuitable
    Result r = repo.reconcile(standard(100));
    CHECK(r.outcome == Outcome::Unknown && r.reason == Reason::SchemaNotAdmitted && r.reconciled);
    CHECK(repo.unresolved(100));                            // guard kept
    CHECK(countStmt("SELECT listing_id") == lockingReads);  // no row read or interpreted
    CHECK(repo.cancel(standard(100)).reason == Reason::PriorOutcomeUnresolved);
    CHECK(clean());
    fake::infoTables[0][1] = "InnoDB";
    r = repo.reconcile(standard(100)); // admission passes again: now definitive
    CHECK(r.outcome == Outcome::Committed && !repo.unresolved(100) && invariantHolds());

    // recreated repository, no prior guard: admission failure establishes one
    fake::reset();
    fake::infoKey = { { "auction_house", "id" } };          // entitlement key missing
    Repository fresh = makeRepo();
    CHECK(!fresh.unresolved(100));
    r = fresh.reconcile(standard(100));
    CHECK(r.outcome == Outcome::Unknown && r.reason == Reason::SchemaNotAdmitted && fresh.unresolved(100));
    CHECK(countStmt("SELECT listing_id") == 0 && untouched() && clean());
    // a different identity still cannot clear that guard
    Request other = standard(100); other.sellerId = 2;
    CHECK(fresh.reconcile(other).reason == Reason::RequestMismatch && fresh.unresolved(100));
}

int main()
{
    testCommit();
    testRefusals();
    testDuplicateTuplesAndRepeat();
    testInconsistentQuarantine();
    testRowCountMismatch();
    testStatementFailures();
    testRollbackFailureAndBegin();
    testCommitFailedBeforeDurable();
    testDurableLostAck();
    testPendingOldSession();
    testConnectionLoss();
    testPurchaseArbitration();
    testNoGameplaySideEffects();
    testAdmission();
    testAdmissionEnforcedBeforeMutation();
    testUnresolvedKeepsOriginalIdentity();
    testBlockSurvivesRecreationWhenReconcileFails();
    testReconcileEnforcesAdmission();
    printf("ah_cancel_repository_test: %d checks, %d failures\n", g_checks, g_failures);
    return g_failures ? 1 : 0;
}
