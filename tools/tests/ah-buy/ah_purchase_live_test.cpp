// AH-BUY-1 live runtime qualification client (disposable MariaDB only; driven by ah_purchase_live.py).
// The REAL src/map/utils/ah_purchase_repository.cpp, ah_cancel_consumer.cpp (running on ah_purchase_return) and
// ah_cancel_repository.cpp on the REAL managed wrapper and x64 MariaDB client. The ledger connections go through the fault
// proxy; the model inventory adapter uses a SEPARATE direct connection to synthetic MyISAM char_inventory (row slot 0 = gil).
// The orchestration in scenario "buy" mirrors ah_purchase::buyItem (precheck -> repository.buy (reserve) -> reconcile on
// Unknown -> deliver -> repository.finalize once granted).
// Usage: client <scenario> <proxyPort> <dbPort> <user> <pw> <db> key=value...
#include "../../../src/common/showmsg.h"
#include "../../../src/common/sql.h"
#include "../../../src/common/taskmgr.h"
#include "../../../src/map/utils/ah_cancel_consumer.h"
#include "../../../src/map/utils/ah_cancel_repository.h"
#include "../../../src/map/utils/ah_purchase_repository.h"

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

static const char *g_user, *g_pw, *g_db;
static unsigned g_proxyPort, g_dbPort;
static std::map<std::string, std::string> g_opt;

static std::string opt(const char* k, const char* d = "") { auto it = g_opt.find(k); return it == g_opt.end() ? d : it->second; }
static unsigned optu(const char* k, unsigned d = 0) { auto it = g_opt.find(k); return it == g_opt.end() ? d : (unsigned)strtoul(it->second.c_str(), nullptr, 10); }
static void fact(const std::string& k, const std::string& v) { printf("FACT %s=%s\n", k.c_str(), v.c_str()); fflush(stdout); }
static void syncPoint(const char* name) { printf("SYNC %s\n", name); fflush(stdout); std::string l; std::getline(std::cin, l); }

static Sql_t* ledgerHandle()
{
    Sql_t* h = Sql_MallocManaged();
    if (h && Sql_Connect(h, g_user, g_pw, "127.0.0.1", (uint16)g_proxyPort, g_db) != SQL_SUCCESS) { Sql_Free(h); return nullptr; }
    return h;
}

static const char* name(ah_cancel::DeliverCode c)
{
    using ah_cancel::DeliverCode;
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
static const char* name(ah_cancel::RecoverCode c)
{
    using ah_cancel::RecoverCode;
    switch (c) {
    case RecoverCode::Nothing: return "Nothing"; case RecoverCode::ReleasedClaim: return "ReleasedClaim";
    case RecoverCode::MarkedUncertain: return "MarkedUncertain"; case RecoverCode::CompletedFromEvidence: return "CompletedFromEvidence";
    case RecoverCode::ReleasedProvenAbsent: return "ReleasedProvenAbsent"; case RecoverCode::AlreadyUncertain: return "AlreadyUncertain";
    case RecoverCode::TooYoung: return "TooYoung"; case RecoverCode::Completed: return "Completed";
    case RecoverCode::IdentityMismatch: return "IdentityMismatch"; case RecoverCode::NotFound: return "NotFound"; default: return "Failed"; }
}
static const char* name(ah_purchase::Outcome o)
{
    using ah_purchase::Outcome;
    switch (o) {
    case Outcome::Committed: return "Committed"; case Outcome::NoListing: return "NoListing"; case Outcome::NoChange: return "NoChange";
    case Outcome::Unknown: return "Unknown"; default: return "Inconsistent"; }
}
static const char* name(ah_purchase::Settle s)
{
    return s == ah_purchase::Settle::Done ? "Done" : s == ah_purchase::Settle::Nothing ? "Nothing" : "Failed";
}
static const char* name(ah_cancel::Outcome o)
{
    using ah_cancel::Outcome;
    switch (o) {
    case Outcome::Committed: return "Committed"; case Outcome::AlreadyCancelled: return "AlreadyCancelled"; case Outcome::NoChange: return "NoChange";
    case Outcome::Unknown: return "Unknown"; default: return "Inconsistent"; }
}

// Model of the production buyer adapter on a direct connection to synthetic MyISAM char_inventory (slot 0 = gil row).
// Write order mirrors production: gil debit, then item add. die= points reproduce a process death at each step.
class ModelBuyer : public ah_cancel::InventoryAdapter
{
public:
    ModelBuyer()
    {
        m_h = Sql_Malloc();
        if (m_h && Sql_Connect(m_h, g_user, g_pw, "127.0.0.1", (uint16)g_dbPort, g_db) != SQL_SUCCESS) { Sql_Free(m_h); m_h = nullptr; }
    }
    ~ModelBuyer() { if (m_h) Sql_Free(m_h); }

    uint32 gil(uint32 charId)
    {
        if (!m_h || Sql_Query(m_h, "SELECT quantity FROM char_inventory WHERE charid = %u AND location = 0 AND slot = 0", charId) != SQL_SUCCESS || Sql_NextRow(m_h) != SQL_SUCCESS) return 0;
        const uint32 v = (uint32)Sql_GetUIntData(m_h, 0);
        Sql_FreeResult(m_h);
        return v;
    }
    uint32 freeSlot(uint32 charId)
    {
        for (uint32 s = 1; s <= 80; ++s)
        {
            if (Sql_Query(m_h, "SELECT 1 FROM char_inventory WHERE charid = %u AND location = 0 AND slot = %u", charId, s) != SQL_SUCCESS) return 0;
            if (Sql_NumRows(m_h) == 0) return s;
        }
        return 0;
    }

    ah_cancel::PrecheckCode precheck(const ah_cancel::GrantRequest& r) override
    {
        using ah_cancel::PrecheckCode;
        if (!m_h) return PrecheckCode::NoAuthority;
        if (opt("pre") == "NoFreeSlot") return PrecheckCode::NoFreeSlot;
        if (r.amount == 0 || gil(r.charId) < r.amount) return PrecheckCode::NoAuthority; // not enough gil (authoritative balance)
        if (freeSlot(r.charId) == 0) return PrecheckCode::NoFreeSlot;
        return PrecheckCode::Ok;
    }

    ah_cancel::GrantResult grant(const ah_cancel::GrantRequest& r) override
    {
        using namespace ah_cancel;
        fact("adapter.calls", "1");
        if (m_h && Sql_Query(m_h, "SELECT state FROM ah_purchase_return WHERE listing_id = %u", r.listingId) == SQL_SUCCESS && Sql_NextRow(m_h) == SQL_SUCCESS)
            fact("adapter.ledger_state_at_call", std::to_string(Sql_GetIntData(m_h, 0)));
        if (opt("die") == "before") { fact("died", "before_debit"); fflush(stdout); _exit(3); }
        if (!m_h) return { GrantOutcome::NotGranted, 0 };
        // revalidate inside grant (precheck is not a reservation)
        if (opt("revalfull") == "1") return { GrantOutcome::NotGranted, 0 }; // bag filled between precheck and grant: nothing written
        if (r.amount == 0 || gil(r.charId) < r.amount) return { GrantOutcome::NotGranted, 0 };
        const uint32 slot = freeSlot(r.charId);
        if (slot == 0) return { GrantOutcome::NotGranted, 0 };
        if (Sql_Query(m_h, "UPDATE char_inventory SET quantity = quantity - %u WHERE charid = %u AND location = 0 AND slot = 0 AND quantity >= %u", r.amount, r.charId, r.amount) != SQL_SUCCESS ||
            Sql_AffectedRows(m_h) != 1)
            return { GrantOutcome::Unknown, 0 }; // a failed statement is not proof of no write
        if (opt("die") == "debit") { fact("died", "after_debit_before_item"); fflush(stdout); _exit(3); }
        if (opt("failadd") == "1") return { GrantOutcome::Unknown, 0 }; // SQL failure of the item insert after the debit (production: ERROR_SLOTID)
        if (Sql_Query(m_h, "INSERT INTO char_inventory (charid, location, slot, itemId, quantity) VALUES (%u, 0, %u, %u, %u)", r.charId, slot, r.itemId, r.quantity) != SQL_SUCCESS)
            return { GrantOutcome::Unknown, slot };
        if (opt("die") == "after") { fact("died", "after_debit_and_item"); fflush(stdout); _exit(3); }
        return { GrantOutcome::Granted, slot };
    }

private:
    Sql_t* m_h = nullptr;
};

static ah_cancel::Delivery deliveryFromOpts(uint32 listing = 0)
{
    ah_cancel::Delivery d;
    d.listingId = listing ? listing : optu("id", 100);
    d.sellerId = optu("buyer", 101);
    d.itemId = (uint16)optu("item", 4096);
    d.stack = (uint8)optu("stack", 0);
    d.stackSize = optu("ss", 0);
    d.amount = optu("bid", 0);
    return d;
}

static ah_purchase::Request requestFromOpts()
{
    ah_purchase::Request q;
    q.buyerId = optu("buyer", 101);
    q.buyerName = opt("name", "Buyer");
    q.itemId = (uint16)optu("item", 4096);
    q.stack = (uint8)optu("stack", 0);
    q.bid = optu("bid", 0);
    return q;
}

int main(int argc, char** argv)
{
    if (argc < 7) return 2;
    const std::string sc = argv[1];
    g_proxyPort = (unsigned)atoi(argv[2]); g_dbPort = (unsigned)atoi(argv[3]); g_user = argv[4]; g_pw = argv[5]; g_db = argv[6];
    for (int i = 7; i < argc; ++i) { const char* eq = strchr(argv[i], '='); if (eq) g_opt[std::string(argv[i], eq - argv[i])] = eq + 1; }

    ModelBuyer inv;
    ah_cancel::Consumer consumer(ledgerHandle, &inv, ah_cancel::Consumer::TokenSource(), "ah_purchase_return");
    ah_purchase::Repository repo(ledgerHandle);
    const std::string tag = opt("tag", "r");

    if (sc == "admit")
    {
        const ah_purchase::Admission a = repo.admitSchema();
        fact("admit.ok", a.ok ? "true" : "false");
        fact("admit.detail", a.detail);
        const ah_cancel::ConsumerAdmission ca = consumer.admitSchema();
        fact("consumer.admit.ok", ca.ok ? "true" : "false");
    }
    else if (sc == "buy" || sc == "buy_sync")
    {
        if (sc == "buy_sync") syncPoint("READY");
        const ah_purchase::Request rq = requestFromOpts();
        ah_cancel::Delivery d = deliveryFromOpts(0);
        d.amount = rq.bid;
        ah_cancel::GrantRequest probe;
        probe.charId = rq.buyerId; probe.itemId = rq.itemId; probe.amount = rq.bid; probe.quantity = rq.stack ? optu("ss", 1) : 1;
        const ah_cancel::PrecheckCode pre = inv.precheck(probe);
        fact(tag + ".precheck", pre == ah_cancel::PrecheckCode::Ok ? "Ok" : pre == ah_cancel::PrecheckCode::NoFreeSlot ? "NoFreeSlot" : "NoGilOrAuthority");
        if (pre != ah_cancel::PrecheckCode::Ok) { fact("done", "1"); return 0; }

        ah_purchase::Result sold = repo.buy(rq);
        fact(tag + ".buy", name(sold.outcome));
        fact(tag + ".reason", std::to_string((int)sold.reason));
        fact(tag + ".listing", std::to_string(sold.listingId));
        fact(tag + ".asking", std::to_string(sold.asking));
        if (sold.outcome == ah_purchase::Outcome::Unknown)
        {
            sold = repo.reconcile(rq, sold.listingId);
            fact(tag + ".reconcile", name(sold.outcome));
            fact(tag + ".reconcile.reason", std::to_string((int)sold.reason));
        }
        if (sold.outcome != ah_purchase::Outcome::Committed) { fact("done", "1"); return 0; }
        if (opt("die") == "aftersale") { fact("died", "after_sale_commit_before_deliver"); fflush(stdout); _exit(3); }
        d.listingId = sold.listingId;
        for (int pass = 0; pass < (int)optu("deliveries", 1); ++pass)
        {
            const ah_cancel::DeliverResult r = consumer.deliver(d);
            fact(tag + ".deliver" + std::to_string(pass), name(r.code));
            fact(tag + ".state" + std::to_string(pass), std::to_string(r.state));
            if (r.code == ah_cancel::DeliverCode::Granted || r.code == ah_cancel::DeliverCode::AlreadyGranted)
            {
                if (opt("die") == "beforefinalize") { fact("died", "after_grant_before_seller_payment"); fflush(stdout); _exit(3); }
                fact(tag + ".finalize" + std::to_string(pass), name(repo.finalize(d.listingId)));
            }
        }
    }
    else if (sc == "deliver")
    {
        const ah_cancel::Delivery d = deliveryFromOpts();
        const ah_cancel::DeliverResult r = consumer.deliver(d);
        fact(tag + ".code", name(r.code));
        fact(tag + ".state", std::to_string(r.state));
        if (r.code == ah_cancel::DeliverCode::Granted || r.code == ah_cancel::DeliverCode::AlreadyGranted)
            fact(tag + ".finalize", name(repo.finalize(d.listingId)));
    }
    else if (sc == "finalize" || sc == "finalize_sync" || sc == "abort" || sc == "abort_sync" || sc == "deliver_sync")
    {
        if (sc.find("_sync") != std::string::npos) syncPoint("READY");
        if (sc[0] == 'f') fact(tag + ".finalize", name(repo.finalize(optu("id", 100))));
        else if (sc[0] == 'a') fact(tag + ".abort", name(repo.abort(optu("id", 100))));
        else fact(tag + ".code", name(consumer.deliver(deliveryFromOpts()).code));
    }
    else if (sc == "recover")
    {
        const ah_cancel::Delivery d = deliveryFromOpts();
        const ah_cancel::RecoverCode r = consumer.recover(d, optu("minage", 0));
        fact(tag + ".recover", name(r));
        if (opt("then") == "deliver") fact(tag + ".then.code", name(consumer.deliver(d).code));
    }
    else if (sc == "cancel" || sc == "cancel_sync")
    {
        if (sc == "cancel_sync") syncPoint("READY");
        ah_cancel::Repository cancel(ledgerHandle);
        ah_cancel::Request q;
        q.listingId = optu("id", 100); q.sellerId = optu("seller", 201); q.itemId = (uint16)optu("item", 4096); q.stack = (uint8)optu("stack", 0); q.price = optu("price", 1000);
        const ah_cancel::Result r = cancel.cancel(q);
        fact(tag + ".cancel", name(r.outcome));
        fact(tag + ".cancel.reason", std::to_string((int)r.reason));
    }
    else
        return 2;
    fact("done", "1");
    return 0;
}
