// AH-TXN-1C live runtime qualification client (disposable MariaDB only; driven by ah_cancel_consumer_live.py).
// The REAL src/map/utils/ah_cancel_consumer.cpp on the REAL managed wrapper and x64 MariaDB client. The ledger
// connection goes through the fault proxy; the test inventory adapter uses a SEPARATE direct connection to
// synthetic MyISAM tables (char_inventory, grant_receipt). No gameplay code, no real AddItem.
// Usage: client <scenario> <proxyPort> <dbPort> <user> <pw> <db> key=value...
#include "../../../src/common/showmsg.h"
#include "../../../src/common/sql.h"
#include "../../../src/common/taskmgr.h"
#include "../../../src/map/utils/ah_cancel_consumer.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <map>
#include <string>

#ifdef _WIN32
#include <process.h>
#endif

int32 _vShowMessage(MSGTYPE, const std::string&) { return 0; }

using namespace ah_cancel;

static const char *g_user, *g_pw, *g_db;
static unsigned g_proxyPort, g_dbPort;
static std::map<std::string, std::string> g_opt;

static std::string opt(const char* k, const char* d = "") { auto it = g_opt.find(k); return it == g_opt.end() ? d : it->second; }
static void fact(const std::string& k, const std::string& v) { printf("FACT %s=%s\n", k.c_str(), v.c_str()); fflush(stdout); }
static void syncPoint(const char* name) { printf("SYNC %s\n", name); fflush(stdout); std::string l; std::getline(std::cin, l); }

static Sql_t* ledgerHandle()
{
    Sql_t* h = Sql_MallocManaged();
    if (h && Sql_Connect(h, g_user, g_pw, "127.0.0.1", (uint16)g_proxyPort, g_db) != SQL_SUCCESS) { Sql_Free(h); return nullptr; }
    return h;
}

static const char* name(DeliverCode c)
{
    switch (c) {
    case DeliverCode::Granted: return "Granted"; case DeliverCode::AlreadyGranted: return "AlreadyGranted";
    case DeliverCode::GrantedUnrecorded: return "GrantedUnrecorded"; case DeliverCode::NotGranted: return "NotGranted";
    case DeliverCode::NotGrantedUnreleased: return "NotGrantedUnreleased"; case DeliverCode::Uncertain: return "Uncertain";
    case DeliverCode::Busy: return "Busy"; case DeliverCode::Blocked: return "Blocked"; case DeliverCode::ClaimLost: return "ClaimLost";
    case DeliverCode::ClaimUnknown: return "ClaimUnknown"; case DeliverCode::AttemptUnconfirmed: return "AttemptUnconfirmed";
    case DeliverCode::PrecheckRefused: return "PrecheckRefused"; case DeliverCode::NotFound: return "NotFound";
    case DeliverCode::IdentityMismatch: return "IdentityMismatch"; case DeliverCode::InvalidRequest: return "InvalidRequest";
    case DeliverCode::SchemaNotAdmitted: return "SchemaNotAdmitted"; case DeliverCode::TransactionUnavailable: return "TransactionUnavailable";
    default: return "StatementFailed"; }
}
static const char* name(RecoverCode c)
{
    switch (c) {
    case RecoverCode::Nothing: return "Nothing"; case RecoverCode::ReleasedClaim: return "ReleasedClaim";
    case RecoverCode::MarkedUncertain: return "MarkedUncertain"; case RecoverCode::CompletedFromEvidence: return "CompletedFromEvidence";
    case RecoverCode::ReleasedProvenAbsent: return "ReleasedProvenAbsent"; case RecoverCode::AlreadyUncertain: return "AlreadyUncertain";
    case RecoverCode::TooYoung: return "TooYoung"; case RecoverCode::Completed: return "Completed";
    case RecoverCode::IdentityMismatch: return "IdentityMismatch"; case RecoverCode::NotFound: return "NotFound"; default: return "Failed"; }
}
static PrecheckCode parsePre(const std::string& s)
{
    if (s == "NoFreeSlot") return PrecheckCode::NoFreeSlot;
    if (s == "RareConflict") return PrecheckCode::RareConflict;
    if (s == "NoAuthority") return PrecheckCode::NoAuthority;
    return PrecheckCode::Ok;
}

// Test inventory adapter on a direct connection to SYNTHETIC MyISAM tables. Write order: inventory row, then the
// adapter's own operation-keyed receipt. The receipt is the only thing verify() trusts.
class LiveInventory : public InventoryAdapter
{
public:
    LiveInventory()
    {
        m_h = Sql_Malloc();
        if (m_h && Sql_Connect(m_h, g_user, g_pw, "127.0.0.1", (uint16)g_dbPort, g_db) != SQL_SUCCESS) { Sql_Free(m_h); m_h = nullptr; }
    }
    ~LiveInventory() { if (m_h) Sql_Free(m_h); }

    PrecheckCode precheck(const GrantRequest&) override { return parsePre(opt("pre")); }

    GrantResult grant(const GrantRequest& r) override
    {
        fact("adapter.calls", "1");
        if (m_h && Sql_Query(m_h, "SELECT state FROM ah_cancel_return WHERE listing_id = %u", r.listingId) == SQL_SUCCESS && Sql_NextRow(m_h) == SQL_SUCCESS)
            fact("adapter.ledger_state_at_call", std::to_string(Sql_GetIntData(m_h, 0)));
        if (opt("die") == "before") { fact("died", "before_write"); fflush(stdout); _exit(3); }
        if (!m_h) return { GrantOutcome::NotGranted, 0 }; // never connected: certain no write
        uint32 slot = 0;
        for (uint32 s = 1; s <= 80 && slot == 0; ++s)
        {
            if (Sql_Query(m_h, "SELECT 1 FROM char_inventory WHERE charid = %u AND location = 0 AND slot = %u", r.charId, s) != SQL_SUCCESS)
                return { GrantOutcome::Unknown, 0 };
            if (Sql_NumRows(m_h) == 0) slot = s;
        }
        if (slot == 0) return { GrantOutcome::NotGranted, 0 }; // revalidation: bag full, nothing written
        if (Sql_Query(m_h, "INSERT INTO char_inventory (charid, location, slot, itemId, quantity) VALUES (%u, 0, %u, %u, %u)", r.charId, slot, r.itemId, r.quantity) != SQL_SUCCESS)
            return { GrantOutcome::Unknown, slot }; // an error alone is not proof of no write
        if (opt("die") == "mid") { fact("died", "after_inventory_before_receipt"); fflush(stdout); _exit(3); }
        if (Sql_Query(m_h, "INSERT INTO grant_receipt (claim_token, listing_id, charid, slot) VALUES (%llu, %u, %u, %u)", (unsigned long long)r.claimToken, r.listingId, r.charId, slot) != SQL_SUCCESS)
            return { GrantOutcome::Unknown, slot };
        if (opt("die") == "after") { fact("died", "after_write"); fflush(stdout); _exit(3); }
        return { GrantOutcome::Granted, slot };
    }

    Evidence verify(const GrantRequest& r) override
    {
        if (opt("evidence") != "1" || !m_h) return Evidence::Unavailable;
        if (Sql_Query(m_h, "SELECT 1 FROM grant_receipt WHERE claim_token = %llu", (unsigned long long)r.claimToken) != SQL_SUCCESS) return Evidence::Unavailable;
        return Sql_NumRows(m_h) == 1 ? Evidence::Proven : Evidence::Unavailable; // absence of a receipt proves nothing
    }

private:
    Sql_t* m_h = nullptr;
};

static Delivery deliveryFromOpts()
{
    Delivery d;
    d.listingId = (uint32)atoi(opt("id", "100").c_str());
    d.sellerId = (uint32)atoi(opt("seller", "1").c_str());
    d.itemId = (uint16)atoi(opt("item", "4096").c_str());
    d.stack = (uint8)atoi(opt("stack", "0").c_str());
    d.stackSize = (uint32)atoi(opt("ss", "0").c_str());
    return d;
}

int main(int argc, char** argv)
{
    if (argc < 7) return 2;
    const std::string sc = argv[1];
    g_proxyPort = (unsigned)atoi(argv[2]); g_dbPort = (unsigned)atoi(argv[3]); g_user = argv[4]; g_pw = argv[5]; g_db = argv[6];
    for (int i = 7; i < argc; ++i) { const char* eq = strchr(argv[i], '='); if (eq) g_opt[std::string(argv[i], eq - argv[i])] = eq + 1; }

    LiveInventory inv;
    Consumer consumer(ledgerHandle, &inv);
    const Delivery d = deliveryFromOpts();
    const std::string tag = opt("tag", "r");
    if (sc == "admit")
    {
        const ConsumerAdmission a = consumer.admitSchema();
        fact("admit.ok", a.ok ? "true" : "false");
        fact("admit.detail", a.detail);
    }
    else if (sc == "deliver" || sc == "deliver2")
    {
        for (int pass = 0; pass < (sc == "deliver2" ? 2 : 1); ++pass)
        {
            const std::string t = tag + std::to_string(pass);
            const DeliverResult r = consumer.deliver(d);
            fact(t + ".code", name(r.code));
            fact(t + ".state", std::to_string(r.state));
            fact(t + ".reconciled", r.reconciled ? "true" : "false");
            fact(t + ".pending_record", consumer.pendingRecord(d.listingId) ? "true" : "false");
        }
    }
    else if (sc == "deliver_sync") // pauses between ledger work and exit so the harness can interleave
    {
        syncPoint("READY");
        const DeliverResult r = consumer.deliver(d);
        fact(tag + ".code", name(r.code));
        fact(tag + ".state", std::to_string(r.state));
    }
    else if (sc == "recover")
    {
        const RecoverCode r = consumer.recover(d, (uint32)atoi(opt("minage", "0").c_str()));
        fact(tag + ".recover", name(r));
        const DeliverResult after = opt("then") == "deliver" ? consumer.deliver(d) : DeliverResult();
        if (opt("then") == "deliver") { fact(tag + ".then.code", name(after.code)); }
    }
    else if (sc == "inspect")
    {
        const Snapshot s = consumer.inspect(d.listingId);
        fact("inspect.found", s.found ? "true" : "false");
        fact("inspect.state", std::to_string(s.state));
        fact("inspect.token", std::to_string((unsigned long long)s.claimToken));
        fact("inspect.slot", std::to_string(s.slot));
    }
    else
        return 2;
    fact("done", "1");
    return 0;
}
