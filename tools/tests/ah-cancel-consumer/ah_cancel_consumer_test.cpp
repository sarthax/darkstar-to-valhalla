// AH-TXN-1C focused offline tests: the REAL src/map/utils/ah_cancel_consumer.cpp on the REAL managed wrapper
// (AH-TXN-1A) against a fake MariaDB client (link-time seam) and a fake InventoryAdapter. The fake models only
// the statements the consumer emits (row locks, transactions, durable vs lost commits). It proves the
// consumer's logic, NOT real InnoDB behaviour. "Process death" = every later statement fails. No database.
#include "../../../src/common/showmsg.h"
#include "../../../src/common/sql.h"
#include "../../../src/common/taskmgr.h"
#include "../../../src/map/utils/ah_cancel_consumer.h"

#include <cstdio>
#include <cstring>
#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <vector>

namespace fake
{
    struct Ent { uint32 seller = 0, item = 0, stack = 0, state = 0; unsigned long long token = 0; uint32 slot = 0, updatedAt = 0; };
    struct Op { uint32 key; Ent e; };
    struct Session
    {
        unsigned long id = 0;
        bool dead = false, inTxn = false, pending = false;
        std::vector<Op> ops;
        uint64_t affected = 0;
    };
    enum class Commit { Success, FailBeforeDurable, DurableLostAck, PendingInFlight };
    struct Fault { std::string match; int skip; bool kill; };
    struct Hook { std::string match; int skip; std::function<void()> fn; };

    std::map<uint32, Ent> committed;
    std::vector<std::unique_ptr<Session>> sessions;
    std::map<MYSQL*, Session*> byHandle;
    std::map<uint32, Session*> lockOwner;
    std::vector<MYSQL*> owned;
    std::vector<std::string> stmts;
    std::vector<Fault> faults;
    std::vector<Hook> hooks;
    std::deque<Commit> commitScript;
    bool failConnect = false, dead = false;
    int failedConnects = 0, connects = 0, closes = 0, liveResults = 0, forbidden = 0, badStmt = 0, commits = 0;
    unsigned long nextId = 100;
    unsigned int lastErrno = 0;
    uint32 now = 1000;
    std::vector<std::vector<std::string>> infoTables, infoKey, infoCols;
    bool failInfo = false;

    struct Result { std::vector<std::vector<std::string>> rows; size_t cols = 0; size_t pos = 0; std::vector<char*> ptrs; std::vector<unsigned long> lens; };
    std::unique_ptr<Result> staged;

    void seed()
    {
        committed.clear();
        Ent a; a.seller = 1; a.item = 4096; a.stack = 0; committed[100] = a;
        Ent b; b.seller = 2; b.item = 8192; b.stack = 1; committed[101] = b;
        Ent c; c.seller = 3; c.item = 9001; c.stack = 0; committed[102] = c;
        infoTables = { { "ah_cancel_return", "InnoDB" } };
        infoKey = { { "listing_id" } };
        infoCols = { {"listing_id","int(10) unsigned","NO"}, {"seller","int(10) unsigned","NO"}, {"itemid","smallint(5) unsigned","NO"}, {"stack","tinyint(1) unsigned","NO"},
                     {"price","int(10) unsigned","NO"}, {"listed_at","int(10) unsigned","NO"}, {"state","tinyint(3) unsigned","NO"}, {"claim_token","bigint(20) unsigned","YES"},
                     {"claimed_at","int(10) unsigned","YES"}, {"grant_slot","smallint(5) unsigned","YES"}, {"updated_at","int(10) unsigned","NO"}, {"created_at","int(10) unsigned","NO"} };
    }
    void reset()
    {
        seed();
        sessions.clear(); byHandle.clear(); lockOwner.clear(); stmts.clear(); faults.clear(); hooks.clear(); commitScript.clear();
        for (MYSQL* m : owned) delete m;
        owned.clear();
        failConnect = dead = failInfo = false;
        failedConnects = connects = closes = liveResults = forbidden = badStmt = commits = 0;
        lastErrno = 0; staged.reset(); now = 1000;
    }
    std::map<uint32, Ent> view(const Session* s)
    {
        auto t = committed;
        for (const Op& o : s->ops) t[o.key] = o.e;
        return t;
    }
    void apply(Session* s) { committed = view(s); s->ops.clear(); }
    void release(Session* s) { for (auto it = lockOwner.begin(); it != lockOwner.end();) it = (it->second == s) ? lockOwner.erase(it) : std::next(it); }
    bool lock(Session* s, uint32 key)
    {
        auto it = lockOwner.find(key);
        if (it != lockOwner.end() && it->second != s) return false;
        lockOwner[key] = s;
        return true;
    }
    void killSession(Session* s) { s->dead = true; s->ops.clear(); s->inTxn = false; release(s); }
    void settle(bool doCommit)
    {
        for (auto& s : sessions)
            if (s->pending) { if (doCommit) apply(s.get()); else s->ops.clear(); release(s.get()); s->pending = false; }
    }
    bool starts(const std::string& q, const char* p) { return q.compare(0, strlen(p), p) == 0; }
    unsigned long long numAfter(const std::string& q, const char* key, size_t from = 0)
    {
        const size_t at = q.find(key, from);
        return at == std::string::npos ? 0 : strtoull(q.c_str() + at + strlen(key), nullptr, 10);
    }
    std::unique_ptr<Result> make(size_t cols, std::vector<std::vector<std::string>> rows)
    {
        auto r = std::make_unique<Result>();
        r->cols = cols; r->rows = std::move(rows);
        return r;
    }
    std::string n(unsigned long long v) { return std::to_string(v); }
}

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
        if (fake::failConnect || fake::dead) { ++fake::failedConnects; return NULL; }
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
        if (q.find("char_inventory") != std::string::npos || q.find("delivery_box") != std::string::npos ||
            q.find("auction_house") != std::string::npos || q.find("char_vars") != std::string::npos)
            ++forbidden;
        for (size_t i = 0; i < hooks.size(); ++i)
            if (q.find(hooks[i].match) != std::string::npos)
            {
                if (hooks[i].skip-- > 0) continue;
                auto fn = hooks[i].fn;
                hooks.erase(hooks.begin() + i);
                fn();
                break;
            }
        if (dead || s->dead) { lastErrno = 2006; return 1; }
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
        if (q.find("@@autocommit") != std::string::npos) { staged = make(1, { { "1" } }); return 0; }
        if (starts(q, "START TRANSACTION")) { s->inTxn = true; s->ops.clear(); return 0; }
        if (starts(q, "SELECT listing_id, seller, itemid, stack, state"))
        {
            const uint32 id = (uint32)numAfter(q, "WHERE listing_id = ");
            if (!lock(s, id)) { lastErrno = 1205; return 1; }
            auto t = view(s);
            std::vector<std::vector<std::string>> rows;
            if (t.count(id))
            {
                const Ent& e = t[id];
                rows.push_back({ n(id), n(e.seller), n(e.item), n(e.stack), n(e.state), n(e.token), n(e.slot), n(now > e.updatedAt ? now - e.updatedAt : 0) });
            }
            staged = make(8, rows);
            return 0;
        }
        if (starts(q, "UPDATE ah_cancel_return SET"))
        {
            const uint32 id = (uint32)numAfter(q, "WHERE listing_id = ");
            if (!lock(s, id)) { lastErrno = 1205; return 1; }
            auto t = view(s);
            const unsigned newState = (unsigned)numAfter(q, "SET state = ");
            const size_t where = q.find("WHERE");
            const bool wantState = q.find("AND state = ", where) != std::string::npos;
            const unsigned expectState = (unsigned)numAfter(q, "AND state = ", where);
            const bool wantToken = q.find("AND claim_token = ", where) != std::string::npos;
            const unsigned long long expectToken = numAfter(q, "AND claim_token = ", where);
            uint64_t rows = 0;
            auto it = t.find(id);
            if (it != t.end() && (!wantState || it->second.state == expectState) && (!wantToken || it->second.token == expectToken))
            {
                Ent e = it->second;
                e.state = newState; e.updatedAt = now;
                const std::string head = q.substr(0, where);
                if (head.find("claim_token = NULL") != std::string::npos) { e.token = 0; e.slot = 0; }
                else if (head.find("SET state = 1, claim_token = ") != std::string::npos) e.token = numAfter(head, "claim_token = ");
                if (head.find("grant_slot = ") != std::string::npos && head.find("grant_slot = NULL") == std::string::npos)
                    e.slot = (uint32)numAfter(head, "grant_slot = ");
                s->ops.push_back({ id, e });
                rows = 1;
            }
            s->affected = rows;
            return 0;
        }
        if (starts(q, "SELECT table_name, engine FROM information_schema.tables")) { if (failInfo) { lastErrno = 1; return 1; } staged = make(2, infoTables); return 0; }
        if (q.find("information_schema.key_column_usage") != std::string::npos) { staged = make(1, infoKey); return 0; }
        if (starts(q, "SELECT column_name, column_type, is_nullable FROM information_schema.columns")) { staged = make(3, infoCols); return 0; }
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
    unsigned long* STDCALL mysql_fetch_lengths(MYSQL_RES* p) { auto* r = (fake::Result*)p; return &r->lens[(r->pos - 1) * r->cols]; }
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
        Session* s = byHandle[m];
        if (s->dead || dead) return 1;
        Commit mode = Commit::Success;
        if (!commitScript.empty()) { mode = commitScript.front(); commitScript.pop_front(); }
        switch (mode)
        {
        case Commit::Success: apply(s); release(s); s->inTxn = false; return 0;
        case Commit::FailBeforeDurable: killSession(s); return 1;
        case Commit::DurableLostAck: apply(s); release(s); s->dead = true; s->inTxn = false; return 1;
        case Commit::PendingInFlight: s->pending = true; s->dead = true; return 1;
        }
        return 1;
    }
    my_bool STDCALL mysql_rollback(MYSQL* m)
    {
        fake::Session* s = fake::byHandle[m];
        s->ops.clear(); fake::release(s); s->inTxn = false;
        return 0;
    }
    my_bool STDCALL mysql_autocommit(MYSQL*, my_bool) { return 0; }
    unsigned long STDCALL mysql_real_escape_string(MYSQL*, char* to, const char* from, unsigned long len) { memcpy(to, from, len); to[len] = 0; return len; }
    unsigned long STDCALL mysql_escape_string(char* to, const char* from, unsigned long len) { memcpy(to, from, len); to[len] = 0; return len; }
    void STDCALL mysql_close(MYSQL* m)
    {
        using namespace fake;
        ++closes;
        auto it = byHandle.find(m);
        if (it != byHandle.end())
        {
            Session* s = it->second;
            if (!s->pending) { s->ops.clear(); release(s); }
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
    if (h && Sql_Connect(h, "u", "p", "127.0.0.1", 3306, "db") != SQL_SUCCESS) { Sql_Free(h); return nullptr; }
    return h;
}

struct Slot { uint32 item, qty; unsigned long long token; };
enum class Mode { Normal, Refuse, WriteLostAck, UnknownNoWrite, DieBeforeWrite, DieAfterWrite };

// Fake inventory adapter: never touches a database; records what the consumer asked for.
struct TestInventory : InventoryAdapter
{
    Mode mode = Mode::Normal;
    std::map<uint32, Slot> slots;
    int calls = 0;
    GrantRequest last;
    unsigned dbStateAtCall = 99;
    unsigned long long dbTokenAtCall = 0;
    std::function<void()> during;
    PrecheckCode pre = PrecheckCode::Ok;     // what the precheck answers
    bool revalidateFails = false;            // state changed between precheck and grant (bag filled, Rare acquired)
    bool trustReceipts = false;              // verify() answers from the adapter's own operation-keyed receipts
    std::set<unsigned long long> receipts;   // tokens whose write completed (adapter-side, operation specific)
    std::set<unsigned long long> absent;     // tokens proven to have written nothing and unable to write late
    int prechecks = 0;
    uint32 slotOverride = 0;                 // report this slot instead of the real one (diagnostic range test)

    uint32 firstFree() const { uint32 s = 1; while (slots.count(s)) ++s; return s; }
    uint32 write(const GrantRequest& r) { const uint32 s = firstFree(); slots[s] = { r.itemId, r.quantity, r.claimToken }; receipts.insert(r.claimToken); return s; }
    int count(uint32 item) const { int c = 0; for (auto& kv : slots) if (kv.second.item == item) c += (int)kv.second.qty; return c; }

    PrecheckCode precheck(const GrantRequest& r) override { ++prechecks; return r.claimToken == 0 ? pre : PrecheckCode::NoAuthority; }
    Evidence verify(const GrantRequest& r) override
    {
        if (!trustReceipts) return Evidence::Unavailable;
        if (receipts.count(r.claimToken)) return Evidence::Proven;
        if (absent.count(r.claimToken)) return Evidence::ProvenAbsent;
        return Evidence::Unavailable;
    }
    GrantResult grant(const GrantRequest& r) override
    {
        ++calls; last = r;
        if (revalidateFails) return { GrantOutcome::NotGranted, 0 };
        auto it = fake::committed.find(r.listingId);
        if (it != fake::committed.end()) { dbStateAtCall = it->second.state; dbTokenAtCall = it->second.token; }
        if (during) { auto f = during; during = nullptr; f(); }
        switch (mode)
        {
        case Mode::Normal: { const uint32 s = write(r); return { GrantOutcome::Granted, slotOverride ? slotOverride : s }; }
        case Mode::Refuse: return { GrantOutcome::NotGranted, 0 };
        case Mode::WriteLostAck: { const uint32 s = write(r); return { GrantOutcome::Unknown, s }; }
        case Mode::UnknownNoWrite: return { GrantOutcome::Unknown, 0 };
        case Mode::DieBeforeWrite: fake::dead = true; absent.insert(r.claimToken); return { GrantOutcome::Unknown, 0 };
        case Mode::DieAfterWrite: { const uint32 s = write(r); fake::dead = true; return { GrantOutcome::Granted, s }; }
        }
        return GrantResult();
    }
};

struct Rig
{
    TestInventory inv;
    unsigned long long nextToken = 1000;
    std::unique_ptr<Consumer> c;
    Rig() { fake::reset(); start(); }
    void start() { c.reset(new Consumer(newHandle, &inv, [this]() { return (uint64_t)++nextToken; })); }
    // "process restart": durable DB state and inventory stay, every in-process structure is new
    void restart() { fake::dead = false; fake::failConnect = false; fake::commitScript.clear(); fake::hooks.clear(); fake::faults.clear(); start(); }
};

static Delivery dlv(uint32 id)
{
    Delivery d;
    if (id == 101) { d.listingId = 101; d.sellerId = 2; d.itemId = 8192; d.stack = 1; d.stackSize = 12; return d; }
    if (id == 102) { d.listingId = 102; d.sellerId = 3; d.itemId = 9001; return d; }
    d.listingId = id; d.sellerId = 1; d.itemId = 4096;
    return d;
}
static unsigned st(uint32 id) { return fake::committed[id].state; }
static bool noLeaks() { return fake::liveResults == 0 && fake::connects + fake::failedConnects == fake::closes; }
static int writes() { int n = 0; for (auto& q : fake::stmts) if (q.compare(0, 6, "UPDATE") == 0) ++n; return n; }

static void testHappyPath()
{
    Rig r;
    DeliverResult d = r.c->deliver(dlv(100));
    CHECK(d.code == DeliverCode::Granted && d.state == 3);
    CHECK(r.inv.calls == 1 && r.inv.last.charId == 1 && r.inv.last.itemId == 4096 && r.inv.last.quantity == 1);
    CHECK(r.inv.dbStateAtCall == 2);                                  // attempt durably recorded BEFORE the grant
    CHECK(r.inv.dbTokenAtCall == r.inv.last.claimToken && r.inv.last.claimToken == 1001);
    CHECK(st(100) == 3 && fake::committed[100].slot == 1 && fake::committed[100].token == 1001);
    CHECK(r.inv.count(4096) == 1);
    CHECK(writes() == 3);                                             // claim, attempt, granted
    d = r.c->deliver(dlv(101));                                       // stacked item uses the stack size
    CHECK(d.code == DeliverCode::Granted && r.inv.last.quantity == 12 && r.inv.count(8192) == 12);
    CHECK(fake::forbidden == 0 && fake::badStmt == 0 && noLeaks());
}

static void testRepeatAndRestartNeverRegrant()
{
    Rig r;
    CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted);
    CHECK(r.c->deliver(dlv(100)).code == DeliverCode::AlreadyGranted);
    r.restart();
    CHECK(r.c->deliver(dlv(100)).code == DeliverCode::AlreadyGranted);
    CHECK(r.inv.calls == 1 && r.inv.count(4096) == 1 && noLeaks());
}

static void testIdentityAndRefusals()
{
    Rig r;
    Delivery bad = dlv(100); bad.sellerId = 9;
    CHECK(r.c->deliver(bad).code == DeliverCode::IdentityMismatch);
    bad = dlv(100); bad.itemId = 1;
    CHECK(r.c->deliver(bad).code == DeliverCode::IdentityMismatch);
    bad = dlv(100); bad.stack = 1; bad.stackSize = 3;
    CHECK(r.c->deliver(bad).code == DeliverCode::IdentityMismatch);
    CHECK(r.c->deliver(dlv(555)).code == DeliverCode::NotFound);
    bad = dlv(101); bad.stackSize = 0;
    CHECK(r.c->deliver(bad).code == DeliverCode::InvalidRequest);
    CHECK(r.c->deliver(Delivery()).code == DeliverCode::InvalidRequest);
    CHECK(r.inv.calls == 0 && writes() == 0 && st(100) == 0 && noLeaks());
}

static void testAdmissionEnforced()
{
    void (*breaks[])() = {
        [] { fake::infoTables[0][1] = "MyISAM"; },
        [] { fake::infoTables.clear(); },
        [] { fake::infoKey = { { "seller" } }; },
        [] { fake::infoKey = { { "listing_id" }, { "seller" } }; },
        [] { fake::infoKey.clear(); },
        [] { fake::infoCols.erase(fake::infoCols.begin() + 7); },   // claim_token missing
        [] { fake::infoCols.erase(fake::infoCols.begin() + 9); },   // grant_slot missing
        [] { fake::failInfo = true; },
        [] { fake::infoCols[7][1] = "bigint(20)"; },                 // signed token
        [] { fake::infoCols[7][1] = "int(10) unsigned"; },           // narrow token
        [] { fake::infoCols[7][2] = "NO"; },                         // token NOT NULL
        [] { fake::infoCols[9][2] = "NO"; },                         // grant_slot NOT NULL: releases would fail forever
        [] { fake::infoCols[9][1] = "tinyint(3) unsigned"; },
        [] { fake::infoCols[6][1] = "varchar(8)"; },
    };
    for (auto brk : breaks)
    {
        Rig r;
        brk();
        CHECK(!r.c->admitSchema().ok);
        CHECK(r.c->deliver(dlv(100)).code == DeliverCode::SchemaNotAdmitted);
        CHECK(r.inv.calls == 0 && writes() == 0 && st(100) == 0 && noLeaks());
        CHECK(r.c->recover(dlv(100), 0) == RecoverCode::Failed);
    }
    Rig ok;
    CHECK(ok.c->admitSchema().ok);
}

static void testDefinitiveNoWriteIsRetryable()
{
    Rig r;
    r.inv.mode = Mode::Refuse;
    DeliverResult d = r.c->deliver(dlv(100));
    CHECK(d.code == DeliverCode::NotGranted && st(100) == 0 && fake::committed[100].token == 0);
    CHECK(r.inv.count(4096) == 0);
    r.inv.mode = Mode::Normal;
    d = r.c->deliver(dlv(100));
    CHECK(d.code == DeliverCode::Granted && r.inv.calls == 2 && r.inv.count(4096) == 1);
    // release failure keeps the attempt record: conservative, becomes uncertain, never silently retried
    Rig u;
    u.inv.mode = Mode::Refuse;
    fake::faults.push_back({ "SET state = 0", 0, false });
    d = u.c->deliver(dlv(100));
    CHECK(d.code == DeliverCode::NotGrantedUnreleased && st(100) == 2);
    u.inv.mode = Mode::Normal;
    CHECK(u.c->deliver(dlv(100)).code == DeliverCode::Busy);
    CHECK(u.c->recover(dlv(100), 0) == RecoverCode::MarkedUncertain && st(100) == 4);
    CHECK(u.c->deliver(dlv(100)).code == DeliverCode::Blocked && u.inv.calls == 1);
    Snapshot s = u.c->inspect(100);
    CHECK(s.found && s.state == 4 && s.claimToken == 1001);
    CHECK(u.c->deliver(dlv(100)).code == DeliverCode::Blocked && u.c->recover(dlv(100), 0) == RecoverCode::AlreadyUncertain);
    CHECK(st(100) == 4 && u.inv.count(4096) == 0 && noLeaks());   // quarantined: no API in this slice mutates state 4
}

static void testUncertainNeverRegrants()
{
    Rig r;
    r.inv.mode = Mode::WriteLostAck;
    DeliverResult d = r.c->deliver(dlv(100));
    CHECK(d.code == DeliverCode::Uncertain && st(100) == 4 && d.slot == 1);
    r.inv.mode = Mode::Normal;
    CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Blocked);
    r.restart();
    CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Blocked);        // obligation survives the restart
    CHECK(r.c->recover(dlv(100), 0) == RecoverCode::AlreadyUncertain);
    CHECK(r.inv.calls == 1 && r.inv.count(4096) == 1);
    CHECK(st(100) == 4 && r.c->inspect(100).claimToken == 1001);
    CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Blocked && r.inv.count(4096) == 1);
    // UnknownNoWrite is also uncertain (the adapter could not prove a negative)
    Rig u;
    u.inv.mode = Mode::UnknownNoWrite;
    CHECK(u.c->deliver(dlv(100)).code == DeliverCode::Uncertain && st(100) == 4);
    // recording the uncertain state fails: stays 2, recovery finishes it, still no regrant
    Rig v;
    v.inv.mode = Mode::WriteLostAck;
    fake::faults.push_back({ "SET state = 4", 0, false });
    DeliverResult dv = v.c->deliver(dlv(100));
    CHECK(dv.code == DeliverCode::Uncertain && dv.state == 2 && st(100) == 2);
    v.restart();
    CHECK(v.c->deliver(dlv(100)).code == DeliverCode::Busy);
    CHECK(v.c->recover(dlv(100), 0) == RecoverCode::MarkedUncertain && st(100) == 4);
    CHECK(v.inv.calls == 1 && v.inv.count(4096) == 1 && noLeaks());
}

static void testSlotReuseIsNotProof()
{
    // grant_slot is diagnostic: recovery never reads inventory and never concludes "granted" from a slot
    for (int variant = 0; variant < 3; ++variant)
    {
        Rig r;
        r.inv.mode = Mode::DieAfterWrite;          // item written to slot 1, then the process dies before the record
        r.c->deliver(dlv(100));
        CHECK(st(100) == 2 && r.inv.count(4096) == 1);
        if (variant == 1) r.inv.slots.clear();     // the player used the item up
        if (variant == 2) { r.inv.slots.clear(); r.inv.slots[1] = { 4096, 1, 0 }; } // an identical item of the player's own now in the slot
        r.restart();
        r.inv.mode = Mode::Normal;
        CHECK(r.c->recover(dlv(100), 0) == RecoverCode::MarkedUncertain && st(100) == 4);
        CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Blocked);
        CHECK(r.inv.calls == 1);                    // never regranted, whatever the slot holds
        CHECK(fake::forbidden == 0 && fake::badStmt == 0);
    }
    Rig r;
    CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && fake::committed[100].slot == 1);
}

static void testCrashWindows()
{
    { // dies before the attempt record: the adapter was never called -> definitively no write, claim released
      Rig r; fake::hooks.push_back({ "SET state = 2", 0, [] { fake::dead = true; } });
      r.c->deliver(dlv(100));
      CHECK(st(100) == 1 && r.inv.calls == 0);
      r.restart();
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Busy);
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::ReleasedClaim && st(100) == 0 && fake::committed[100].token == 0);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && r.inv.calls == 1 && r.inv.count(4096) == 1); }
    { // dies inside the adapter before any write
      Rig r; r.inv.mode = Mode::DieBeforeWrite; r.c->deliver(dlv(100));
      CHECK(st(100) == 2 && r.inv.count(4096) == 0);
      r.restart(); r.inv.mode = Mode::Normal;
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::MarkedUncertain);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Blocked && r.inv.calls == 1);   // not retried automatically
      CHECK(r.inv.calls == 1 && r.inv.count(4096) == 0); }                               // stranded for review, not regranted
    { // dies inside the adapter after the write
      Rig r; r.inv.mode = Mode::DieAfterWrite; r.c->deliver(dlv(100));
      r.restart(); r.inv.mode = Mode::Normal;
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::MarkedUncertain);
      CHECK(st(100) == 4 && r.inv.calls == 1 && r.inv.count(4096) == 1); }
    { // dies after the adapter, before the granted record
      Rig r; fake::hooks.push_back({ "SET state = 3", 0, [] { fake::dead = true; } });
      r.c->deliver(dlv(100));
      CHECK(st(100) == 2 && r.inv.count(4096) == 1 && r.c->pendingRecord(100));
      r.restart();
      CHECK(!r.c->pendingRecord(100));                                                // process-local memory is gone
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::MarkedUncertain && r.inv.calls == 1); }
    { // age gate: a young attempt belongs to a possibly live consumer
      Rig r; r.inv.mode = Mode::DieBeforeWrite; r.c->deliver(dlv(100)); r.restart();
      fake::now += 5;
      CHECK(r.c->recover(dlv(100), 60) == RecoverCode::TooYoung && st(100) == 2);
      fake::now += 60;
      CHECK(r.c->recover(dlv(100), 60) == RecoverCode::MarkedUncertain && st(100) == 4); }
    CHECK(noLeaks());
}

static void testLostAcknowledgements()
{
    using fake::Commit;
    { // claim: durable but acknowledgement lost -> an unknown claim outcome NEVER permits the grant, even though a
      // fresh-session read now shows our own token; the stale claim is released by recover() and granted later
      Rig r; fake::commitScript = { Commit::DurableLostAck };
      DeliverResult d = r.c->deliver(dlv(100));
      CHECK(d.code == DeliverCode::ClaimUnknown && d.reconciled && r.inv.calls == 0 && st(100) == 1 && writes() == 1);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Busy && r.inv.calls == 0);
      r.restart();
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::ReleasedClaim && st(100) == 0);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && r.inv.calls == 1 && r.inv.count(4096) == 1); }
    { // claim: not durable -> definitely not claimed, adapter never called
      Rig r; fake::commitScript = { Commit::FailBeforeDurable };
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::ClaimLost);
      CHECK(r.inv.calls == 0 && st(100) == 0); }
    { // claim: still in flight -> the read blocks, no grant, nothing guessed
      Rig r; fake::commitScript = { Commit::PendingInFlight };
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::ClaimUnknown);
      CHECK(r.inv.calls == 0);
      fake::settle(true);                                                      // the old session finally commits
      CHECK(st(100) == 1);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Busy);                 // the durable claim is respected
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::ReleasedClaim);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && r.inv.calls == 1); }
    { // attempt record: durable, acknowledgement lost -> confirmed by read, then granted
      Rig r; fake::commitScript = { Commit::Success, Commit::DurableLostAck };
      DeliverResult d = r.c->deliver(dlv(100));
      CHECK(d.code == DeliverCode::Granted && r.inv.calls == 1 && r.inv.dbStateAtCall == 2); }
    { // attempt record: not durable -> no grant, claim stays state 1 for recovery
      Rig r; fake::commitScript = { Commit::Success, Commit::FailBeforeDurable };
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::AttemptUnconfirmed);
      CHECK(r.inv.calls == 0 && st(100) == 1); }
    { // attempt record: in flight -> no grant
      Rig r; fake::commitScript = { Commit::Success, Commit::PendingInFlight };
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::AttemptUnconfirmed);
      CHECK(r.inv.calls == 0); }
    { // granted record: lost acknowledgement -> confirmed, reported as Granted
      Rig r; fake::commitScript = { Commit::Success, Commit::Success, Commit::DurableLostAck };
      DeliverResult d = r.c->deliver(dlv(100));
      CHECK(d.code == DeliverCode::Granted && d.reconciled && st(100) == 3 && r.inv.calls == 1); }
    { // granted record: not durable -> unrecorded; a later call in the same process records it without regranting
      Rig r; fake::commitScript = { Commit::Success, Commit::Success, Commit::FailBeforeDurable };
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::GrantedUnrecorded && r.c->pendingRecord(100) && st(100) == 2);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && !r.c->pendingRecord(100) && st(100) == 3);
      CHECK(r.inv.calls == 1 && r.inv.count(4096) == 1); }
    { // same, but the process restarts first: the unrecorded grant becomes uncertain, never regranted
      Rig r; fake::commitScript = { Commit::Success, Commit::Success, Commit::FailBeforeDurable };
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::GrantedUnrecorded);
      r.restart();
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Busy);
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::MarkedUncertain);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Blocked && r.inv.calls == 1 && r.inv.count(4096) == 1); }
    { // granted record in flight, later settles as committed: confirmed from the durable row, no regrant
      Rig r; fake::commitScript = { Commit::Success, Commit::Success, Commit::PendingInFlight };
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::GrantedUnrecorded && r.c->pendingRecord(100));
      fake::settle(true);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && st(100) == 3 && r.inv.calls == 1); }
    CHECK(fake::badStmt == 0 && noLeaks());
}

static uint64_t seven() { return 7000; }

static void testCompetingConsumers()
{
    { // B arrives while A is inside the adapter: Busy, adapter B never called
      Rig a; TestInventory invB; Consumer b(newHandle, &invB, seven);
      DeliverResult inner;
      a.inv.during = [&] { inner = b.deliver(dlv(100)); };
      CHECK(a.c->deliver(dlv(100)).code == DeliverCode::Granted);
      CHECK(inner.code == DeliverCode::Busy && invB.calls == 0);
      CHECK(b.deliver(dlv(100)).code == DeliverCode::AlreadyGranted && invB.calls == 0 && a.inv.count(4096) == 1); }
    { // the claim compare-and-set is the last line of defence: another consumer wins between B's read and B's UPDATE
      Rig a; TestInventory invB; Consumer b(newHandle, &invB, seven);
      fake::hooks.push_back({ "SET state = 1, claim_token", 0, [] { fake::committed[100].state = 1; fake::committed[100].token = 555; } });
      DeliverResult d = b.deliver(dlv(100));
      CHECK(d.code == DeliverCode::ClaimLost && invB.calls == 0 && fake::committed[100].token == 555); }
    { // A is stalled between claim and attempt; recovery releases its claim; A's attempt compare-and-set fails
      Rig a; TestInventory invB; Consumer b(newHandle, &invB, seven);
      fake::hooks.push_back({ "SET state = 2", 0, [&] { fake::hooks.clear(); CHECK(b.recover(dlv(100), 0) == RecoverCode::ReleasedClaim); } });
      CHECK(a.c->deliver(dlv(100)).code == DeliverCode::ClaimLost && a.inv.calls == 0);
      CHECK(b.deliver(dlv(100)).code == DeliverCode::Granted && invB.calls == 1 && invB.count(4096) == 1 && a.inv.calls == 0); }
    { // recovery marks A's in-flight attempt uncertain while A grants: A cannot overwrite it, an operator decides
      Rig a; TestInventory invB; Consumer b(newHandle, &invB, seven);
      a.inv.during = [&] { CHECK(b.recover(dlv(100), 0) == RecoverCode::MarkedUncertain); };
      DeliverResult d = a.c->deliver(dlv(100));
      CHECK(d.code == DeliverCode::GrantedUnrecorded && st(100) == 4 && !a.c->pendingRecord(100));
      CHECK(b.deliver(dlv(100)).code == DeliverCode::Blocked && invB.calls == 0);
      CHECK(a.inv.count(4096) == 1 && st(100) == 4); }
    { // dead consumer A, live consumer B: B respects the durable claim and never takes over without recovery
      Rig a; TestInventory invB; Consumer b(newHandle, &invB, seven);
      a.inv.mode = Mode::DieBeforeWrite; a.c->deliver(dlv(100)); fake::dead = false;
      CHECK(b.deliver(dlv(100)).code == DeliverCode::Busy && invB.calls == 0); }
    { // independent listings do not interfere
      Rig a; TestInventory invB; Consumer b(newHandle, &invB, seven);
      CHECK(a.c->deliver(dlv(100)).code == DeliverCode::Granted && b.deliver(dlv(102)).code == DeliverCode::Granted);
      CHECK(a.inv.count(4096) == 1 && invB.count(9001) == 1); }
    CHECK(fake::forbidden == 0 && fake::badStmt == 0);
}

static void testPrecheckRefusalsAndRevalidation()
{
    const PrecheckCode refusals[] = { PrecheckCode::NoFreeSlot, PrecheckCode::RareConflict, PrecheckCode::ItemInvalid,
                                      PrecheckCode::QuantityInvalid, PrecheckCode::NoAuthority };
    for (PrecheckCode pc : refusals)
    {
        Rig r;
        r.inv.pre = pc;
        const DeliverResult d = r.c->deliver(dlv(100));
        CHECK(d.code == DeliverCode::PrecheckRefused && d.precheck == pc);
        CHECK(r.inv.calls == 0 && r.inv.prechecks == 1 && writes() == 0 && st(100) == 0 && fake::committed[100].token == 0);
        r.inv.pre = PrecheckCode::Ok;
        CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && r.inv.calls == 1 && r.inv.count(4096) == 1);
    }
    // a precheck is not a reservation: the bag fills (or a Rare copy arrives) before the effect, grant() revalidates
    Rig r;
    r.inv.revalidateFails = true;
    DeliverResult d = r.c->deliver(dlv(100));
    CHECK(d.code == DeliverCode::NotGranted && r.inv.prechecks == 1 && r.inv.calls == 1 && r.inv.count(4096) == 0 && st(100) == 0);
    r.inv.revalidateFails = false;
    CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && r.inv.count(4096) == 1);
    // the precheck sees the claim-free request; the repeat delivery of a finished obligation does not even precheck
    const int before = r.inv.prechecks;
    CHECK(r.c->deliver(dlv(100)).code == DeliverCode::AlreadyGranted && r.inv.prechecks == before);
    CHECK(fake::forbidden == 0 && fake::badStmt == 0 && noLeaks());
}

static void testSlotRangeAndPendingIdentity()
{
    // an adapter slot beyond the diagnostic column's range must not block recording the confirmed grant
    { Rig r; r.inv.slotOverride = 70000; DeliverResult d = r.c->deliver(dlv(100));
      CHECK(d.code == DeliverCode::Granted && st(100) == 3 && r.inv.count(4096) == 1); }
    // confirmed grant, record unconfirmed: the pending entry only answers for the same identity
    { Rig r; fake::faults.push_back({ "SET state = 3", 0, false });
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::GrantedUnrecorded && r.c->pendingRecord(100));
      Delivery other = dlv(100); other.sellerId = 9;
      CHECK(r.c->deliver(other).code == DeliverCode::IdentityMismatch && r.inv.calls == 1);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && st(100) == 3 && r.inv.calls == 1); }
}

static void testEvidenceDrivenRecovery()
{
    // trusted operation-specific evidence: Proven completes WITHOUT a second grant, whatever the slot holds
    for (int variant = 0; variant < 3; ++variant)
    {
        Rig r; r.inv.trustReceipts = true; r.inv.mode = Mode::DieAfterWrite;
        r.c->deliver(dlv(100));
        CHECK(st(100) == 2 && r.inv.count(4096) == 1);
        if (variant == 1) r.inv.slots.clear();                                         // item consumed
        if (variant == 2) { r.inv.slots.clear(); r.inv.slots[1] = { 4096, 1, 0 }; }    // identical item of the player's own
        r.restart(); r.inv.mode = Mode::Normal;
        CHECK(r.c->recover(dlv(100), 0) == RecoverCode::CompletedFromEvidence && st(100) == 3);
        CHECK(r.inv.calls == 1 && r.c->deliver(dlv(100)).code == DeliverCode::AlreadyGranted && r.inv.calls == 1);
    }
    // positive proof of absence returns the obligation to pending; exactly one grant follows
    { Rig r; r.inv.trustReceipts = true; r.inv.mode = Mode::DieBeforeWrite; r.c->deliver(dlv(100));
      r.restart(); r.inv.mode = Mode::Normal;
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::ReleasedProvenAbsent && st(100) == 0 && fake::committed[100].token == 0);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Granted && r.inv.calls == 2 && r.inv.count(4096) == 1); }
    // no trusted evidence (the default): quarantine, never completed from a matching tuple, never regranted
    { Rig r; r.inv.mode = Mode::DieAfterWrite; r.c->deliver(dlv(100)); r.restart(); r.inv.mode = Mode::Normal;
      CHECK(r.inv.slots.count(1) == 1);                                                // a matching row exists and is ignored
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::MarkedUncertain && st(100) == 4);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Blocked && r.inv.calls == 1); }
    // the quarantine write itself fails: the blocking state 2 stays and keeps blocking
    { Rig r; r.inv.mode = Mode::DieAfterWrite; r.c->deliver(dlv(100)); r.restart(); r.inv.mode = Mode::Normal;
      fake::faults.push_back({ "SET state = 4", 0, false });
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::Failed && st(100) == 2);
      CHECK(r.c->deliver(dlv(100)).code == DeliverCode::Busy && r.inv.calls == 1);
      CHECK(r.c->recover(dlv(100), 0) == RecoverCode::MarkedUncertain && st(100) == 4); }
    // stale/mismatched identity at recovery changes nothing
    { Rig r; r.inv.trustReceipts = true; r.inv.mode = Mode::DieAfterWrite; r.c->deliver(dlv(100)); r.restart();
      Delivery bad = dlv(100); bad.sellerId = 9;
      CHECK(r.c->recover(bad, 0) == RecoverCode::IdentityMismatch && st(100) == 2); }
    // no operator mutation API: a quarantined row only changes outside this module
    { Rig r; r.inv.mode = Mode::UnknownNoWrite; r.c->deliver(dlv(100)); r.restart();
      CHECK(st(100) == 4 && r.c->recover(dlv(100), 0) == RecoverCode::AlreadyUncertain && r.c->deliver(dlv(100)).code == DeliverCode::Blocked); }
    CHECK(fake::forbidden == 0 && fake::badStmt == 0 && noLeaks());
}

int main()
{
    testHappyPath(); testRepeatAndRestartNeverRegrant(); testIdentityAndRefusals(); testAdmissionEnforced();
    testDefinitiveNoWriteIsRetryable(); testUncertainNeverRegrants(); testSlotReuseIsNotProof(); testCrashWindows();
    testLostAcknowledgements(); testCompetingConsumers(); testPrecheckRefusalsAndRevalidation(); testSlotRangeAndPendingIdentity(); testEvidenceDrivenRecovery();
    printf("ah_cancel_consumer_test: %d checks, %d failures\n", g_checks, g_failures);
    return g_failures != 0;
}
