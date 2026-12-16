#include "ah_purchase_repository.h"

#include <cctype>
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <set>
#include <vector>

namespace ah_purchase
{
namespace
{
    enum class Read { Row, None, Error };

    class Session
    {
    public:
        explicit Session(Sql_t* handle) : m_h(handle) {}
        ~Session() { close(); }
        Session(const Session&) = delete;
        Session& operator=(const Session&) = delete;

        bool begin() { return m_h && Sql_ManagedAcquire(m_h, &m_owner) && Sql_ManagedBegin(m_h, m_owner); }
        bool exec(const char* query) { return Sql_ManagedQueryStr(m_h, m_owner, query) == SQL_SUCCESS; }
        bool execf(const char* format, ...)
        {
            char buffer[900];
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
    };

    bool toU32(const std::string& s, uint32* v)
    {
        if (s.empty() || s.size() > 10) return false;
        char* end = nullptr;
        const unsigned long long x = strtoull(s.c_str(), &end, 10);
        if (end != s.c_str() + s.size() || x > 0xFFFFFFFFull) return false;
        *v = (uint32)x;
        return true;
    }

    bool validName(const std::string& n)
    {
        if (n.empty() || n.size() > 15) return false;
        for (char c : n) if (!isalnum((unsigned char)c)) return false;
        return true;
    }

    bool validRequest(const Request& r) { return r.buyerId != 0 && r.itemId != 0 && r.stack <= 1 && r.bid != 0 && validName(r.buyerName); }

    // Read-only schema admission on an open transaction session.
    Admission admit(Session& s)
    {
        std::vector<std::string> row;
        if (!s.exec("SELECT table_name, engine FROM information_schema.tables WHERE table_schema = DATABASE() "
                    "AND table_name IN ('auction_house', 'delivery_box', 'ah_purchase_return', 'ah_purchase_abort')"))
            return { false, "table query failed" };
        std::set<std::string> seen;
        Read r;
        while ((r = s.fetchText(&row, 2)) == Read::Row)
        {
            if (row[1] != "InnoDB") return { false, row[0] + " is not InnoDB (" + row[1] + ")" };
            seen.insert(row[0]);
        }
        if (r == Read::Error) return { false, "table result error" };
        s.freeResult();
        if (seen.size() != 4) return { false, "auction_house, delivery_box, ah_purchase_return or ah_purchase_abort missing" };

        if (!s.exec("SELECT column_name FROM information_schema.key_column_usage WHERE table_schema = DATABASE() "
                    "AND table_name = 'ah_purchase_return' AND constraint_name = 'PRIMARY' ORDER BY ordinal_position"))
            return { false, "key query failed" };
        std::vector<std::string> keys;
        while ((r = s.fetchText(&row, 1)) == Read::Row) keys.push_back(row[0]);
        if (r == Read::Error) return { false, "key result error" };
        s.freeResult();
        if (keys != std::vector<std::string>{ "listing_id" }) return { false, "ah_purchase_return primary key must be exactly listing_id" };

        const struct { const char* table; const char* columns[14]; } required[] = {
            { "auction_house", { "id", "itemid", "stack", "seller", "price", "buyer_name", "sale", "sell_date", "date", nullptr } },
            { "ah_purchase_return", { "listing_id", "seller", "itemid", "stack", "price", "asking", "vendor", "listed_at", "state", "created_at", "open_buyer", "settled", nullptr } },
        };
        for (const auto& want : required)
        {
            char q[320];
            snprintf(q, sizeof(q), "SELECT column_name FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = '%s'", want.table);
            if (!s.exec(q)) return { false, "column query failed" };
            std::set<std::string> have;
            while ((r = s.fetchText(&row, 1)) == Read::Row) have.insert(row[0]);
            if (r == Read::Error) return { false, "column result error" };
            s.freeResult();
            for (const char* column : want.columns)
                if (column && !have.count(column)) return { false, std::string(want.table) + " lacks column " + column };
        }

        // The seller's proceeds are paid by this trigger in the same statement as the sale; without it a sale pays nobody.
        if (!s.exec("SELECT trigger_name FROM information_schema.triggers WHERE trigger_schema = DATABASE() "
                    "AND trigger_name IN ('auction_house_buy', 'delivery_box_insert')"))
            return { false, "trigger query failed" };
        size_t triggers = 0;
        while ((r = s.fetchText(&row, 1)) == Read::Row) ++triggers;
        if (r == Read::Error) return { false, "trigger result error" };
        s.freeResult();
        if (triggers != 2) return { false, "auction_house_buy / delivery_box_insert triggers missing" };
        return { true, "ok" };
    }
}

Repository::Repository(HandleFactory factory) : m_factory(std::move(factory)) {}

Admission Repository::admitSchema()
{
    Session s(m_factory ? m_factory() : nullptr);
    if (!s.begin()) return { false, "no session" };
    const Admission a = admit(s);
    s.rollback();
    return a;
}

Result Repository::buy(const Request& rq)
{
    Result out;
    if (!validRequest(rq)) { out.reason = Reason::InvalidRequest; return out; }

    Session s(m_factory ? m_factory() : nullptr);
    if (!s.begin()) { out.reason = Reason::TransactionUnavailable; return out; }
    if (!admit(s).ok) { out.reason = Reason::SchemaNotAdmitted; return out; }

    // Lowest eligible asking price, oldest first on ties. The locking read serializes competing buyers, cancels and
    // expiry on the chosen row; a loser re-reads after the winner commits and no longer matches it.
    if (!s.execf("SELECT id, seller, price, date FROM auction_house WHERE itemid = %u AND stack = %u AND buyer_name IS NULL "
                 "AND sale = 0 AND price <= %u ORDER BY price ASC, date ASC, id ASC LIMIT 1 FOR UPDATE",
                 (uint32)rq.itemId, (uint32)rq.stack, rq.bid))
    { s.rollback(); out.reason = Reason::StatementFailed; return out; }
    std::vector<std::string> c;
    uint32 id = 0, vendor = 0, asking = 0, listed = 0;
    Read r = s.fetchText(&c, 4);
    if (r == Read::Error) { s.rollback(); out.reason = Reason::StatementFailed; return out; }
    if (r == Read::None) { s.freeResult(); s.rollback(); out.outcome = Outcome::NoListing; return out; }
    if (!toU32(c[0], &id) || !toU32(c[1], &vendor) || !toU32(c[2], &asking) || !toU32(c[3], &listed) || id == 0 || asking > rq.bid)
    { s.rollback(); out.reason = Reason::StatementFailed; return out; }
    if (s.fetchText(&c, 4) != Read::None) { s.rollback(); out.reason = Reason::RowCountMismatch; return out; }
    s.freeResult();
    out.listingId = id; out.asking = asking; out.vendorId = vendor;

    // One open obligation per buyer (AH-BUY-2): an unpaid or unverified purchase is not backed by any gil reservation,
    // so another bid could commit more than the buyer holds. A buyer lives on one map thread, so a plain read suffices
    // (a locking read on the empty range would take gap locks and deadlock unrelated buyers' inserts).
    // It must come AFTER the listing lock: a consistent read first would open the snapshot before the lock wait, and
    // MariaDB's snapshot isolation would then fail the locking read for a buyer who lost a race.
    {
        if (!s.execf("SELECT listing_id FROM ah_purchase_return WHERE seller = %u AND state <> 3 LIMIT 1", rq.buyerId))
        { s.rollback(); out.reason = Reason::StatementFailed; return out; }
        std::vector<std::string> open;
        const Read got = s.fetchText(&open, 1);
        s.freeResult();
        if (got != Read::None) { s.rollback(); out.reason = got == Read::Row ? Reason::OpenObligation : Reason::StatementFailed; return out; }
    }

    // AH-GIL-1: reserve, do not sell. buyer_name takes the listing away from other buyers, cancel and expiry; sale stays 0,
    // so the seller is not paid and no history exists until the buyer's debit and item are confirmed (finalize()).
    uint64 rows = 0;
    if (!s.execf("UPDATE auction_house SET buyer_name = '%s' WHERE id = %u AND buyer_name IS NULL AND sale = 0",
                 rq.buyerName.c_str(), id) ||
        !s.affected(&rows) || rows != 1)
    { s.rollback(); out.reason = rows ? Reason::RowCountMismatch : Reason::StatementFailed; return out; }

    if (!s.execf("INSERT INTO ah_purchase_return (listing_id, seller, itemid, stack, price, asking, vendor, listed_at, state, created_at) "
                 "VALUES (%u, %u, %u, %u, %u, %u, %u, %u, 0, UNIX_TIMESTAMP())",
                 id, rq.buyerId, (uint32)rq.itemId, (uint32)rq.stack, rq.bid, asking, vendor, listed) ||
        !s.affected(&rows) || rows != 1)
    { s.rollback(); out.reason = Reason::StatementFailed; return out; }

    switch (s.commit())
    {
    case SqlCommitResult::Committed: out.outcome = Outcome::Committed; return out;
    case SqlCommitResult::NotAttempted: out.reason = Reason::TransactionUnavailable; return out;
    default:
        out.outcome = Outcome::Unknown;
        m_unresolved[id] = rq;
        return out;
    }
}

Result Repository::reconcile(const Request& rq, uint32 listingId)
{
    Result out;
    out.listingId = listingId;
    if (!validRequest(rq) || listingId == 0) { out.reason = Reason::InvalidRequest; return out; }
    auto guard = m_unresolved.find(listingId);
    if (guard == m_unresolved.end()) { out.reason = Reason::InvalidRequest; return out; }
    if (guard->second.buyerId != rq.buyerId || guard->second.bid != rq.bid || guard->second.itemId != rq.itemId)
    { out.reason = Reason::InvalidRequest; return out; }

    Session s(m_factory ? m_factory() : nullptr);
    if (!s.begin()) { out.outcome = Outcome::Unknown; out.reason = Reason::ReconcileBlocked; return out; }
    // Locking reads: a still-pending old transaction on these rows blocks them, so an early answer is impossible.
    std::vector<std::string> c;
    bool obligation = false;
    uint32 recipient = 0, bid = 0, asking = 0, vendor = 0;
    if (!s.execf("SELECT seller, price, asking, vendor FROM ah_purchase_return WHERE listing_id = %u FOR UPDATE", listingId))
    { s.rollback(); out.outcome = Outcome::Unknown; out.reason = Reason::ReconcileBlocked; return out; }
    Read r = s.fetchText(&c, 4);
    if (r == Read::Error) { s.rollback(); out.outcome = Outcome::Unknown; out.reason = Reason::ReconcileBlocked; return out; }
    if (r == Read::Row)
    {
        if (!toU32(c[0], &recipient) || !toU32(c[1], &bid) || !toU32(c[2], &asking) || !toU32(c[3], &vendor))
        { s.rollback(); out.outcome = Outcome::Inconsistent; return out; }
        obligation = true;
    }
    s.freeResult();
    if (obligation)
    {
        s.rollback();
        if (recipient == rq.buyerId && bid == rq.bid)
        {
            m_unresolved.erase(listingId);
            out.outcome = Outcome::Committed; out.reconciled = true; out.asking = asking; out.vendorId = vendor;
            return out;
        }
        out.outcome = Outcome::Inconsistent; // an obligation for this listing belongs to someone else / another bid
        return out;
    }
    // No obligation: provably not committed only if the listing is still unsold (sale and obligation commit together).
    if (!s.execf("SELECT sale, IFNULL(buyer_name, '') FROM auction_house WHERE id = %u FOR UPDATE", listingId))
    { s.rollback(); out.outcome = Outcome::Unknown; out.reason = Reason::ReconcileBlocked; return out; }
    r = s.fetchText(&c, 2);
    if (r == Read::Error) { s.rollback(); out.outcome = Outcome::Unknown; out.reason = Reason::ReconcileBlocked; return out; }
    s.freeResult();
    s.rollback();
    if (r == Read::Row && c[0] == "0" && c[1].empty())
    {
        m_unresolved.erase(listingId);
        out.outcome = Outcome::NoChange; out.reason = Reason::NotCommitted; out.reconciled = true;
        return out;
    }
    // Sold or gone without a matching obligation (or the row vanished): never guess.
    out.outcome = Outcome::Inconsistent;
    return out;
}

Settle Repository::finalize(uint32 listingId)
{
    Session s(m_factory ? m_factory() : nullptr);
    if (listingId == 0 || !s.begin() || !admit(s).ok) return Settle::Failed;
    std::vector<std::string> c;
    // Lock order everywhere: listing first, then obligation.
    if (!s.execf("SELECT id FROM auction_house WHERE id = %u AND sale = 0 AND buyer_name IS NOT NULL FOR UPDATE", listingId))
    { s.rollback(); return Settle::Failed; }
    Read r = s.fetchText(&c, 1);
    s.freeResult();
    if (r != Read::Row) { s.rollback(); return r == Read::None ? Settle::Nothing : Settle::Failed; }
    if (!s.execf("SELECT price FROM ah_purchase_return WHERE listing_id = %u AND state = 3 FOR UPDATE", listingId))
    { s.rollback(); return Settle::Failed; }
    r = s.fetchText(&c, 1);
    s.freeResult();
    uint32 bid = 0;
    if (r != Read::Row) { s.rollback(); return r == Read::None ? Settle::Nothing : Settle::Failed; }
    if (!toU32(c[0], &bid) || bid == 0) { s.rollback(); return Settle::Failed; }
    uint64 rows = 0;
    if (!s.execf("UPDATE auction_house SET sale = %u, sell_date = UNIX_TIMESTAMP() WHERE id = %u AND sale = 0", bid, listingId) ||
        !s.affected(&rows) || rows != 1)
    { s.rollback(); return Settle::Failed; }
    if (!s.execf("UPDATE ah_purchase_return SET settled = 1 WHERE listing_id = %u AND state = 3", listingId) || !s.affected(&rows) || rows > 1)
    { s.rollback(); return Settle::Failed; }
    // An unresolved COMMIT is reported as Failed; a later call reads the truth and does nothing if it committed.
    return s.commit() == SqlCommitResult::Committed ? Settle::Done : Settle::Failed;
}

Settle Repository::abort(uint32 listingId)
{
    Session s(m_factory ? m_factory() : nullptr);
    if (listingId == 0 || !s.begin() || !admit(s).ok) return Settle::Failed;
    std::vector<std::string> c;
    if (!s.execf("SELECT sale FROM auction_house WHERE id = %u FOR UPDATE", listingId))
    { s.rollback(); return Settle::Failed; }
    Read r = s.fetchText(&c, 1);
    s.freeResult();
    if (r == Read::Error) { s.rollback(); return Settle::Failed; }
    const bool listed = r == Read::Row;
    if (listed && c[0] != "0") { s.rollback(); return Settle::Nothing; } // already sold and paid: never undone here
    if (!s.execf("SELECT state FROM ah_purchase_return WHERE listing_id = %u AND state IN (0, 1) FOR UPDATE", listingId))
    { s.rollback(); return Settle::Failed; }
    r = s.fetchText(&c, 1);
    s.freeResult();
    if (r != Read::Row) { s.rollback(); return r == Read::None ? Settle::Nothing : Settle::Failed; }
    uint64 rows = 0;
    if (!s.execf("INSERT INTO ah_purchase_abort (listing_id, buyer, vendor, itemid, stack, price, created_at, aborted_at) "
                 "SELECT listing_id, seller, vendor, itemid, stack, price, created_at, UNIX_TIMESTAMP() "
                 "FROM ah_purchase_return WHERE listing_id = %u AND state IN (0, 1)", listingId) ||
        !s.affected(&rows) || rows != 1 ||
        !s.execf("DELETE FROM ah_purchase_return WHERE listing_id = %u AND state IN (0, 1)", listingId) ||
        !s.affected(&rows) || rows != 1)
    { s.rollback(); return Settle::Failed; }
    if (listed && (!s.execf("UPDATE auction_house SET buyer_name = NULL WHERE id = %u AND sale = 0 AND buyer_name IS NOT NULL", listingId) ||
                   !s.affected(&rows) || rows != 1))
    { s.rollback(); return Settle::Failed; }
    return s.commit() == SqlCommitResult::Committed ? Settle::Done : Settle::Failed;
}
}
