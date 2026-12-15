#include "ah_cancel_consumer.h"

#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <memory>
#include <random>
#include <set>
#include <vector>

namespace ah_cancel
{
namespace
{
    enum class Read { Row, None, Error };

    // One dedicated managed handle with its owner capability. Every exit frees it.
    class Session
    {
    public:
        explicit Session(Sql_t* handle, const std::string& table = std::string("ah_cancel_return")) : m_h(handle), m_table(table) {}
        ~Session() { close(); }
        Session(const Session&) = delete;
        Session& operator=(const Session&) = delete;

        bool begin() { return m_h && Sql_ManagedAcquire(m_h, &m_owner) && Sql_ManagedBegin(m_h, m_owner); }
        bool exec(const char* query)
        {
            if (m_table == "ah_cancel_return") return Sql_ManagedQueryStr(m_h, m_owner, query) == SQL_SUCCESS;
            // The same obligation state machine can run on a sibling table with identical columns (purchase obligations).
            std::string text(query);
            static const std::string kDefault("ah_cancel_return");
            for (size_t at = text.find(kDefault); at != std::string::npos; at = text.find(kDefault, at + m_table.size()))
                text.replace(at, kDefault.size(), m_table);
            return Sql_ManagedQueryStr(m_h, m_owner, text.c_str()) == SQL_SUCCESS;
        }
        bool execf(const char* format, ...)
        {
            char buffer[768];
            va_list args;
            va_start(args, format);
            const int n = vsnprintf(buffer, sizeof(buffer), format, args);
            va_end(args);
            return n > 0 && n < (int)sizeof(buffer) && exec(buffer);
        }
        bool affected(uint64* rows) { return Sql_ManagedAffectedRows(m_h, m_owner, rows); }

        Read fetchText(std::vector<std::string>* out, size_t columns)
        {
            const int32 rc = Sql_ManagedNextRow(m_h, m_owner);
            if (rc == SQL_NO_DATA) return Read::None;
            if (rc != SQL_SUCCESS) return Read::Error;
            out->clear();
            for (size_t i = 0; i < columns; ++i)
            {
                char* data = nullptr;
                size_t length = 0;
                if (!Sql_ManagedGetData(m_h, m_owner, i, &data, &length)) return Read::Error;
                out->push_back(data ? std::string(data, length) : std::string());
            }
            return Read::Row;
        }
        void freeResult() { Sql_ManagedFreeResult(m_h, m_owner); }
        SqlCommitResult commit() { return Sql_ManagedCommit(m_h, m_owner); }
        bool rollback() { return Sql_ManagedRollback(m_h, m_owner); }
        void close()
        {
            if (!m_h) return;
            if (!Sql_ManagedDiscard(m_h, m_owner)) Sql_Free(m_h);
            m_h = nullptr;
        }

    private:
        Sql_t*   m_h;
        SqlOwner m_owner;
        std::string m_table;
    };

    struct Row
    {
        bool     present = false;
        uint32   seller = 0, item = 0, stack = 0;
        uint8    state = 0;
        uint64_t token = 0;
        uint32   slot = 0;
        uint32   age = 0;
    };

    bool parseU64(const std::string& s, unsigned long long* v)
    {
        if (s.empty() || s.size() > 20) return false;
        char* end = nullptr;
        *v = strtoull(s.c_str(), &end, 10);
        return end == s.c_str() + s.size();
    }

    // Locking read: a still-pending transaction on the key blocks it, so it never answers early.
    bool readRow(Session& s, uint32 listingId, Row* row)
    {
        if (!s.execf("SELECT listing_id, seller, itemid, stack, state, IFNULL(claim_token, 0), IFNULL(grant_slot, 0), "
                     "GREATEST(CAST(UNIX_TIMESTAMP() AS SIGNED) - CAST(updated_at AS SIGNED), 0) "
                     "FROM ah_cancel_return WHERE listing_id = %u FOR UPDATE", listingId))
            return false;
        std::vector<std::string> c;
        Read r = s.fetchText(&c, 8);
        if (r == Read::Error) return false;
        if (r == Read::Row)
        {
            unsigned long long v[8] = {};
            for (int i = 0; i < 8; ++i)
                if (!parseU64(c[i], &v[i])) return false;
            if (v[0] != listingId || v[1] > 0xFFFFFFFFull || v[2] > 0xFFFFull || v[3] > 0xFFull || v[4] > 0xFFull || v[6] > 0xFFFFFFFFull)
                return false;
            row->present = true;
            row->seller = (uint32)v[1]; row->item = (uint32)v[2]; row->stack = (uint32)v[3];
            row->state = (uint8)v[4]; row->token = v[5]; row->slot = (uint32)v[6];
            row->age = v[7] > 0xFFFFFFFFull ? 0xFFFFFFFFu : (uint32)v[7];
            if (s.fetchText(&c, 8) != Read::None) return false; // primary key: at most one row
        }
        s.freeResult();
        return true;
    }

    // Read-only schema admission on an open transaction session.
    ConsumerAdmission admit(Session& s)
    {
        std::vector<std::string> row;
        if (!s.exec("SELECT table_name, engine FROM information_schema.tables WHERE table_schema = DATABASE() "
                    "AND table_name = 'ah_cancel_return'"))
            return { false, "table query failed" };
        int found = 0;
        Read r;
        while ((r = s.fetchText(&row, 2)) == Read::Row)
        {
            if (row[1] != "InnoDB") return { false, "ah_cancel_return is not InnoDB (" + row[1] + ")" };
            ++found;
        }
        if (r == Read::Error) return { false, "table result error" };
        s.freeResult();
        if (found != 1) return { false, "ah_cancel_return missing" };

        if (!s.exec("SELECT column_name FROM information_schema.key_column_usage WHERE table_schema = DATABASE() "
                    "AND table_name = 'ah_cancel_return' AND constraint_name = 'PRIMARY' ORDER BY ordinal_position"))
            return { false, "key query failed" };
        std::vector<std::string> keys;
        while ((r = s.fetchText(&row, 1)) == Read::Row) keys.push_back(row[0]);
        if (r == Read::Error) return { false, "key result error" };
        s.freeResult();
        if (keys != std::vector<std::string>{ "listing_id" }) return { false, "primary key must be exactly listing_id" };

        if (!s.exec("SELECT column_name, column_type, is_nullable FROM information_schema.columns WHERE table_schema = DATABASE() "
                    "AND table_name = 'ah_cancel_return'"))
            return { false, "column query failed" };
        std::set<std::string> have;
        std::map<std::string, std::pair<std::string, std::string>> shape;
        while ((r = s.fetchText(&row, 3)) == Read::Row) { have.insert(row[0]); shape[row[0]] = { row[1], row[2] }; }
        if (r == Read::Error) return { false, "column result error" };
        s.freeResult();
        for (const char* column : { "listing_id", "seller", "itemid", "stack", "state", "claim_token", "claimed_at", "grant_slot", "updated_at" })
            if (!have.count(column)) return { false, std::string("ah_cancel_return lacks column ") + column };
        // Shapes the compare-and-set and release statements depend on: a narrower/signed token or a NOT NULL
        // grant_slot would make every transition miss or make releases fail forever.
        auto typeIs = [&](const char* col, const char* base, bool unsig, const char* nullable) {
            const auto& sh = shape[col];
            return sh.first.compare(0, strlen(base), base) == 0 && (sh.first.find("unsigned") != std::string::npos) == unsig && sh.second == nullable;
        };
        if (!typeIs("claim_token", "bigint", true, "YES")) return { false, "claim_token must be bigint unsigned NULL" };
        if (!typeIs("grant_slot", "smallint", true, "YES")) return { false, "grant_slot must be smallint unsigned NULL" };
        if (!typeIs("claimed_at", "int", true, "YES")) return { false, "claimed_at must be int unsigned NULL" };
        if (!typeIs("state", "tinyint", true, "NO")) return { false, "state must be tinyint unsigned NOT NULL" };
        return { true, "ok" };
    }

    // grant_slot is smallint unsigned diagnostics; an out-of-range slot is recorded as 0 so it can never break a transition.
    uint32 diagSlot(uint32 slot) { return slot <= 65535 ? slot : 0; }

    enum class Step { Applied, Lost, Unknown, Failed };

    // One compare-and-set UPDATE in its own transaction. Applied only when exactly one row changed and the
    // COMMIT is confirmed. Unknown means the COMMIT outcome is unresolved (caller must read, never retry blindly).
    Step cas(const Consumer::HandleFactory& factory, const std::string& table, const char* format, ...)
    {
        char query[768];
        va_list args;
        va_start(args, format);
        const int n = vsnprintf(query, sizeof(query), format, args);
        va_end(args);
        if (n <= 0 || n >= (int)sizeof(query)) return Step::Failed;

        Session s(factory ? factory() : nullptr, table);
        if (!s.begin()) return Step::Failed;
        if (!s.exec(query)) return Step::Failed;
        uint64 rows = 0;
        if (!s.affected(&rows)) return Step::Failed;
        if (rows == 0) { s.rollback(); return Step::Lost; }
        if (rows != 1) { s.rollback(); return Step::Failed; }
        switch (s.commit())
        {
        case SqlCommitResult::Committed: return Step::Applied;
        case SqlCommitResult::NotAttempted: return Step::Failed;
        default: return Step::Unknown;
        }
    }

    bool readFresh(const Consumer::HandleFactory& factory, const std::string& table, uint32 listingId, Row* row)
    {
        Session s(factory ? factory() : nullptr, table);
        if (!s.begin()) return false;
        if (!readRow(s, listingId, row)) return false;
        s.rollback();
        return true;
    }

    unsigned long long ull(uint64_t v) { return (unsigned long long)v; }
}

Consumer::Consumer(HandleFactory factory, InventoryAdapter* adapter, TokenSource tokens, std::string table)
    : m_factory(std::move(factory)), m_adapter(adapter), m_tokens(std::move(tokens)), m_table(table.empty() ? std::string("ah_cancel_return") : std::move(table))
{
    if (!m_tokens)
    {
        auto gen = std::make_shared<std::mt19937_64>(((uint64_t)std::random_device{}() << 32) ^ std::random_device{}());
        m_tokens = [gen]() { uint64_t v; do { v = (*gen)(); } while (v == 0); return v; };
    }
}

ConsumerAdmission Consumer::admitSchema()
{
    Session s(m_factory ? m_factory() : nullptr, m_table);
    if (!s.begin()) return { false, "no transactional session" };
    const ConsumerAdmission a = admit(s);
    s.rollback();
    return a;
}

Snapshot Consumer::inspect(uint32 listingId)
{
    Snapshot snap;
    Row row;
    if (!readFresh(m_factory, m_table, listingId, &row) || !row.present) return snap;
    snap.found = true; snap.seller = row.seller; snap.itemId = row.item; snap.stack = row.stack;
    snap.state = row.state; snap.claimToken = row.token; snap.slot = row.slot; snap.ageSeconds = row.age;
    return snap;
}

// Records an adapter-confirmed grant that could not be recorded earlier. True only when state 3 is confirmed
// for our own token. Drops the pending entry once the durable state moved on (then an operator decides).
bool Consumer::completePending(uint32 listingId)
{
    const auto pend = m_pending.find(listingId);
    if (pend == m_pending.end()) return false;
    const Pending p = pend->second;
    Step st = cas(m_factory, m_table, "UPDATE ah_cancel_return SET state = 3, grant_slot = %u, updated_at = UNIX_TIMESTAMP() "
                  "WHERE listing_id = %u AND state = 2 AND claim_token = %llu", diagSlot(p.slot), listingId, ull(p.token));
    if (st == Step::Applied) { m_pending.erase(listingId); return true; }
    if (st == Step::Failed) return false;
    Row seen; // Lost or Unknown: the durable row decides
    if (!readFresh(m_factory, m_table, listingId, &seen) || !seen.present) return false;
    if (seen.state == 3 && seen.token == p.token) { m_pending.erase(listingId); return true; }
    if (seen.state != 2) m_pending.erase(listingId); // moved on (e.g. 4): left for review
    return false;
}

DeliverResult Consumer::deliver(const Delivery& d)
{
    DeliverResult out;
    if (d.listingId == 0 || d.sellerId == 0 || d.itemId == 0 || d.stack > 1 || (d.stack != 0 && d.stackSize == 0) || !m_adapter)
    {
        out.code = DeliverCode::InvalidRequest;
        return out;
    }
    const uint32 quantity = d.stack ? d.stackSize : 1;

    // The adapter already confirmed a grant in this process but the record is unconfirmed: finish the record,
    // never grant again.
    auto pend = m_pending.find(d.listingId);
    if (pend != m_pending.end())
    {
        if (pend->second.seller != d.sellerId || pend->second.item != d.itemId)
        {
            out.code = DeliverCode::IdentityMismatch;
            return out;
        }
        out.claimToken = pend->second.token; out.slot = pend->second.slot; out.state = 2;
        const bool done = completePending(d.listingId);
        out.code = done ? DeliverCode::Granted : DeliverCode::GrantedUnrecorded;
        if (done) out.state = 3;
        return out;
    }

    // ---- 1. admission, identity check and CLAIM in one locked transaction -------------------------------
    uint64_t token = 0;
    {
        Session s(m_factory ? m_factory() : nullptr, m_table);
        if (!s.begin()) { out.code = DeliverCode::TransactionUnavailable; return out; }
        if (!admit(s).ok) { out.code = DeliverCode::SchemaNotAdmitted; return out; }
        Row row;
        if (!readRow(s, d.listingId, &row)) { out.code = DeliverCode::StatementFailed; return out; }
        if (!row.present) { out.code = DeliverCode::NotFound; return out; }
        out.state = row.state; out.claimToken = row.token; out.slot = row.slot;
        if (row.seller != d.sellerId || row.item != d.itemId || row.stack != d.stack)
        {
            s.rollback();
            out.code = DeliverCode::IdentityMismatch;
            return out;
        }
        switch (row.state)
        {
        case 0: break;
        case 3: s.rollback(); out.code = DeliverCode::AlreadyGranted; return out;
        case 4: s.rollback(); out.code = DeliverCode::Blocked; return out;
        case 1: case 2: s.rollback(); out.code = DeliverCode::Busy; return out;
        default: s.rollback(); out.code = DeliverCode::StatementFailed; return out;
        }
        // Precheck (not a reservation) before anything is claimed; the adapter repeats it inside grant().
        GrantRequest probe;
        probe.listingId = d.listingId; probe.charId = d.sellerId; probe.itemId = d.itemId; probe.quantity = quantity; probe.amount = d.amount;
        out.precheck = m_adapter->precheck(probe);
        if (out.precheck != PrecheckCode::Ok) { s.rollback(); out.code = DeliverCode::PrecheckRefused; return out; }
        token = m_tokens();
        if (token == 0) { s.rollback(); out.code = DeliverCode::StatementFailed; return out; }
        if (!s.execf("UPDATE ah_cancel_return SET state = 1, claim_token = %llu, claimed_at = UNIX_TIMESTAMP(), "
                     "updated_at = UNIX_TIMESTAMP() WHERE listing_id = %u AND state = 0", ull(token), d.listingId))
        {
            out.code = DeliverCode::StatementFailed;
            return out;
        }
        uint64 rows = 0;
        if (!s.affected(&rows) || rows != 1) { s.rollback(); out.code = rows == 0 ? DeliverCode::ClaimLost : DeliverCode::StatementFailed; return out; }
        const SqlCommitResult cr = s.commit();
        out.claimToken = token; out.state = 1;
        if (cr == SqlCommitResult::NotAttempted) { out.code = DeliverCode::StatementFailed; out.claimToken = 0; return out; }
        if (cr == SqlCommitResult::Unknown)
        {
            s.close();
            Row seen;
            if (!readFresh(m_factory, m_table, d.listingId, &seen) || !seen.present) { out.code = DeliverCode::ClaimUnknown; return out; }
            out.reconciled = true; out.state = seen.state;
            // An unresolved claim COMMIT never permits a grant, even when the read now shows our own token:
            // the state-1 row is released later by recover(), never granted from here.
            out.code = (seen.state == 1 && seen.token == token) ? DeliverCode::ClaimUnknown : DeliverCode::ClaimLost;
            return out;
        }
    }

    // ---- 2. durable ATTEMPT record, confirmed BEFORE the adapter is called ------------------------------
    {
        const Step st = cas(m_factory, m_table, "UPDATE ah_cancel_return SET state = 2, updated_at = UNIX_TIMESTAMP() "
                            "WHERE listing_id = %u AND state = 1 AND claim_token = %llu", d.listingId, ull(token));
        if (st == Step::Lost) { out.code = DeliverCode::ClaimLost; return out; }
        if (st == Step::Failed) { out.code = DeliverCode::AttemptUnconfirmed; return out; }
        if (st == Step::Unknown)
        {
            Row seen;
            if (!readFresh(m_factory, m_table, d.listingId, &seen) || !seen.present || !(seen.state == 2 && seen.token == token))
            {
                out.code = DeliverCode::AttemptUnconfirmed; // state stays 1 (recover releases) or unreadable
                out.reconciled = true;
                return out;
            }
            out.reconciled = true;
        }
        out.state = 2;
    }

    // ---- 3. the grant (never reached without a confirmed claim AND a confirmed attempt record) -------------
    GrantRequest request;
    request.listingId = d.listingId; request.charId = d.sellerId; request.itemId = d.itemId; request.amount = d.amount;
    request.quantity = quantity; request.claimToken = token;
    const GrantResult grant = m_adapter->grant(request);
    out.slot = grant.slot;

    // ---- 4. record the outcome --------------------------------------------------------------------------
    switch (grant.outcome)
    {
    case GrantOutcome::Granted:
    {
        const Step st = cas(m_factory, m_table, "UPDATE ah_cancel_return SET state = 3, grant_slot = %u, updated_at = UNIX_TIMESTAMP() "
                            "WHERE listing_id = %u AND state = 2 AND claim_token = %llu", diagSlot(grant.slot), d.listingId, ull(token));
        if (st == Step::Applied) { out.code = DeliverCode::Granted; out.state = 3; return out; }
        if (st == Step::Unknown || st == Step::Lost)
        {
            Row seen;
            if (readFresh(m_factory, m_table, d.listingId, &seen) && seen.present && seen.state == 3 && seen.token == token)
            {
                out.code = DeliverCode::Granted; out.state = 3; out.reconciled = true;
                return out;
            }
        }
        if (st != Step::Lost) m_pending[d.listingId] = { token, grant.slot, d.sellerId, d.itemId }; // state is still (or may still be) 2
        out.code = DeliverCode::GrantedUnrecorded;
        return out;
    }
    case GrantOutcome::NotGranted:
    {
        const Step st = cas(m_factory, m_table, "UPDATE ah_cancel_return SET state = 0, claim_token = NULL, claimed_at = NULL, grant_slot = NULL, "
                            "updated_at = UNIX_TIMESTAMP() WHERE listing_id = %u AND state = 2 AND claim_token = %llu", d.listingId, ull(token));
        out.code = st == Step::Applied ? DeliverCode::NotGranted : DeliverCode::NotGrantedUnreleased;
        out.state = st == Step::Applied ? 0 : 2;
        return out;
    }
    default:
    {
        const Step st = cas(m_factory, m_table, "UPDATE ah_cancel_return SET state = 4, grant_slot = %u, updated_at = UNIX_TIMESTAMP() "
                            "WHERE listing_id = %u AND state = 2 AND claim_token = %llu", diagSlot(grant.slot), d.listingId, ull(token));
        out.code = DeliverCode::Uncertain;
        out.state = st == Step::Applied ? 4 : 2; // 2 is conservative: recovery marks it 4
        return out;
    }
    }
}

RecoverCode Consumer::recover(const Delivery& d, uint32 minAgeSeconds)
{
    const uint32 listingId = d.listingId;
    if (m_pending.count(listingId))
    {
        if (completePending(listingId)) return RecoverCode::Completed;
        if (m_pending.count(listingId)) return RecoverCode::Failed; // confirmed grant, record unresolved: never mark it uncertain
    }

    Session s(m_factory ? m_factory() : nullptr, m_table);
    if (!s.begin() || !admit(s).ok) return RecoverCode::Failed;
    Row row;
    if (!readRow(s, listingId, &row)) return RecoverCode::Failed;
    if (!row.present) return RecoverCode::NotFound;
    if (row.seller != d.sellerId || row.item != d.itemId || row.stack != d.stack) { s.rollback(); return RecoverCode::IdentityMismatch; }
    if (row.state == 0 || row.state == 3) { s.rollback(); return RecoverCode::Nothing; }
    if (row.state == 4) { s.rollback(); return RecoverCode::AlreadyUncertain; }
    if (row.age < minAgeSeconds) { s.rollback(); return RecoverCode::TooYoung; }

    bool ok;
    RecoverCode result;
    if (row.state == 1) // no attempt record exists: the adapter was never called, definitively no write
    {
        ok = s.execf("UPDATE ah_cancel_return SET state = 0, claim_token = NULL, claimed_at = NULL, grant_slot = NULL, "
                     "updated_at = UNIX_TIMESTAMP() WHERE listing_id = %u AND state = 1 AND claim_token = %llu", listingId, ull(row.token));
        result = RecoverCode::ReleasedClaim;
    }
    else // state 2: a grant may have happened; only operation-specific adapter evidence may decide, never a slot or tuple
    {
        GrantRequest request;
        request.listingId = listingId; request.charId = row.seller; request.itemId = (uint16)row.item;
        request.quantity = row.stack ? d.stackSize : 1; request.amount = d.amount; request.claimToken = row.token;
        const Evidence evidence = (m_adapter && request.quantity != 0) ? m_adapter->verify(request) : Evidence::Unavailable;
        if (evidence == Evidence::Proven)
        {
            ok = s.execf("UPDATE ah_cancel_return SET state = 3, updated_at = UNIX_TIMESTAMP() "
                         "WHERE listing_id = %u AND state = 2 AND claim_token = %llu", listingId, ull(row.token));
            result = RecoverCode::CompletedFromEvidence;
        }
        else if (evidence == Evidence::ProvenAbsent)
        {
            ok = s.execf("UPDATE ah_cancel_return SET state = 0, claim_token = NULL, claimed_at = NULL, grant_slot = NULL, "
                         "updated_at = UNIX_TIMESTAMP() WHERE listing_id = %u AND state = 2 AND claim_token = %llu", listingId, ull(row.token));
            result = RecoverCode::ReleasedProvenAbsent;
        }
        else
        {
            ok = s.execf("UPDATE ah_cancel_return SET state = 4, updated_at = UNIX_TIMESTAMP() "
                         "WHERE listing_id = %u AND state = 2 AND claim_token = %llu", listingId, ull(row.token));
            result = RecoverCode::MarkedUncertain;
        }
    }
    uint64 rows = 0;
    if (!ok || !s.affected(&rows) || rows != 1) { s.rollback(); return RecoverCode::Failed; }
    return s.commit() == SqlCommitResult::Committed ? result : RecoverCode::Failed;
}
}
