#include "ah_cancel_repository.h"

#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <map>
#include <set>
#include <vector>

namespace ah_cancel
{
namespace
{
    struct State
    {
        bool   entPresent = false;
        uint32 entSeller = 0, entItem = 0, entStack = 0, entPrice = 0;
        bool   rowPresent = false;
        uint32 rowSeller = 0, rowItem = 0, rowStack = 0, rowPrice = 0, rowSale = 0, rowDate = 0;
    };

    enum class Read { Row, None, Error };

    // One dedicated managed handle with its owner capability. Every exit frees it.
    class Session
    {
    public:
        explicit Session(Sql_t* handle) : m_h(handle) {}
        ~Session() { close(); }
        Session(const Session&) = delete;
        Session& operator=(const Session&) = delete;

        bool begin()
        {
            return m_h && Sql_ManagedAcquire(m_h, &m_owner) && Sql_ManagedBegin(m_h, m_owner);
        }

        bool exec(const char* query)
        {
            return Sql_ManagedQueryStr(m_h, m_owner, query) == SQL_SUCCESS;
        }

        bool execf(const char* format, ...)
        {
            char buffer[640];
            va_list args;
            va_start(args, format);
            const int n = vsnprintf(buffer, sizeof(buffer), format, args);
            va_end(args);
            return n > 0 && n < (int)sizeof(buffer) && exec(buffer);
        }

        bool affected(uint64* rows) { return Sql_ManagedAffectedRows(m_h, m_owner, rows); }

        // Reads the next row as unsigned numbers (at most 8 columns).
        Read fetch(uint32* out, size_t columns)
        {
            const int32 rc = Sql_ManagedNextRow(m_h, m_owner);
            if (rc == SQL_NO_DATA) return Read::None;
            if (rc != SQL_SUCCESS) return Read::Error;
            for (size_t i = 0; i < columns; ++i)
            {
                char* data = nullptr;
                size_t length = 0;
                if (!Sql_ManagedGetData(m_h, m_owner, i, &data, &length) || !data || length == 0 || length > 10)
                    return Read::Error;
                char* end = nullptr;
                const unsigned long long v = strtoull(data, &end, 10);
                if (end != data + length || v > 0xFFFFFFFFull) return Read::Error;
                out[i] = (uint32)v;
            }
            return Read::Row;
        }

        // Text rows for schema admission.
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

        // Frees the handle promptly: Discard while an owner is held (the server
        // rolls back anything uncommitted), Sql_Free once released or quarantined.
        void close()
        {
            if (!m_h) return;
            if (!Sql_ManagedDiscard(m_h, m_owner)) Sql_Free(m_h);
            m_h = nullptr;
        }

    private:
        Sql_t*  m_h;
        SqlOwner m_owner;
    };

    // Locks and reads, in a fixed order (entitlement, then listing), the two
    // rows that define one cancellation. FOR UPDATE makes a still-pending
    // transaction on either key block this read.
    bool readState(Session& s, uint32 listingId, State* st)
    {
        uint32 v[8] = {};
        if (!s.execf("SELECT listing_id, seller, itemid, stack, price FROM ah_cancel_return WHERE listing_id = %u FOR UPDATE", listingId))
            return false;
        Read r = s.fetch(v, 5);
        if (r == Read::Error) return false;
        if (r == Read::Row)
        {
            if (v[0] != listingId) return false;
            st->entPresent = true;
            st->entSeller = v[1]; st->entItem = v[2]; st->entStack = v[3]; st->entPrice = v[4];
            if (s.fetch(v, 5) != Read::None) return false; // primary key: at most one row
        }
        s.freeResult();

        if (!s.execf("SELECT id, seller, itemid, stack, price, IF(buyer_name IS NULL, sale, GREATEST(sale, 1)), date FROM auction_house WHERE id = %u FOR UPDATE", listingId))
            return false;
        r = s.fetch(v, 7);
        if (r == Read::Error) return false;
        if (r == Read::Row)
        {
            if (v[0] != listingId) return false;
            st->rowPresent = true;
            st->rowSeller = v[1]; st->rowItem = v[2]; st->rowStack = v[3]; st->rowPrice = v[4];
            st->rowSale = v[5]; st->rowDate = v[6];
            if (s.fetch(v, 7) != Read::None) return false;
        }
        s.freeResult();
        return true;
    }

    bool entMatches(const State& st, const Request& rq)
    {
        return st.entSeller == rq.sellerId && st.entItem == rq.itemId &&
               st.entStack == rq.stack && st.entPrice == rq.price;
    }

    // Why a listing with no entitlement cannot be cancelled with this request.
    // Reason::None means the request matches an unsold listing exactly.
    Reason refusalFor(const State& st, const Request& rq)
    {
        if (!st.rowPresent) return Reason::NotFound;
        if (st.rowSeller != rq.sellerId) return Reason::WrongSeller;
        if (st.rowSale != 0) return Reason::Sold;
        if (st.rowItem != rq.itemId || st.rowStack != rq.stack || st.rowPrice != rq.price) return Reason::TupleMismatch;
        return Reason::None;
    }

    bool sameIdentity(const Request& a, const Request& b)
    {
        return a.listingId == b.listingId && a.sellerId == b.sellerId && a.itemId == b.itemId &&
               a.stack == b.stack && a.price == b.price;
    }

    // Read-only schema admission on an open transaction session.
    AdmissionResult admit(Session& s)
    {
        std::vector<std::string> row;
        int innodb = 0;
        if (!s.exec("SELECT table_name, engine FROM information_schema.tables WHERE table_schema = DATABASE() "
                    "AND table_name IN ('auction_house', 'ah_cancel_return')"))
            return { false, "table query failed" };
        Read r;
        while ((r = s.fetchText(&row, 2)) == Read::Row)
        {
            if (row[1] != "InnoDB") return { false, row[0] + " is not InnoDB (" + row[1] + ")" };
            ++innodb;
        }
        if (r == Read::Error) return { false, "table result error" };
        s.freeResult();
        if (innodb != 2) return { false, "auction_house or ah_cancel_return missing" };

        if (!s.exec("SELECT table_name, column_name FROM information_schema.key_column_usage WHERE table_schema = DATABASE() "
                    "AND table_name IN ('auction_house', 'ah_cancel_return') AND constraint_name = 'PRIMARY' "
                    "ORDER BY table_name, ordinal_position"))
            return { false, "key query failed" };
        std::map<std::string, std::vector<std::string>> keys;
        while ((r = s.fetchText(&row, 2)) == Read::Row) keys[row[0]].push_back(row[1]);
        if (r == Read::Error) return { false, "key result error" };
        s.freeResult();
        if (keys["auction_house"] != std::vector<std::string>{ "id" })
            return { false, "auction_house primary key must be exactly id" };
        if (keys["ah_cancel_return"] != std::vector<std::string>{ "listing_id" })
            return { false, "ah_cancel_return primary key must be exactly listing_id" };

        const struct { const char* table; const char* columns[9]; } required[] = {
            { "auction_house", { "id", "seller", "itemid", "stack", "price", "sale", "date", "buyer_name", nullptr } },
            { "ah_cancel_return", { "listing_id", "seller", "itemid", "stack", "price", "listed_at", "state", "created_at" } },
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
        return { true, "ok" };
    }
}

Repository::Repository(HandleFactory factory) : m_factory(std::move(factory)) {}

Result Repository::cancel(const Request& rq)
{
    if (m_quarantined.count(rq.listingId)) return { Outcome::Inconsistent, Reason::PriorInconsistent, false };
    // A listing whose last COMMIT is unresolved is never retried automatically.
    if (m_unresolved.count(rq.listingId)) return { Outcome::Unknown, Reason::PriorOutcomeUnresolved, false };

    Session s(m_factory ? m_factory() : nullptr);
    if (!s.begin()) return { Outcome::NoChange, Reason::TransactionUnavailable, false };

    // Nothing is locked or written until the schema is proven suitable (same
    // session, read-only; the transaction is still empty here).
    if (!admit(s).ok)
        return { Outcome::NoChange, Reason::SchemaNotAdmitted, false };

    State st;
    if (!readState(s, rq.listingId, &st))
        return { Outcome::NoChange, Reason::StatementFailed, false }; // never reached COMMIT; session freed on return

    if (st.entPresent)
    {
        if (st.rowPresent)
        {
            m_quarantined.insert(rq.listingId); // listing and obligation both exist
            s.rollback();
            return { Outcome::Inconsistent, Reason::IdentityConflict, false };
        }
        const Result r = entMatches(st, rq) ? Result{ Outcome::AlreadyCancelled, Reason::None, false }
                                            : Result{ Outcome::NoChange, Reason::IdentityConflict, false };
        s.rollback();
        return r;
    }

    const Reason refusal = refusalFor(st, rq);
    if (refusal != Reason::None)
    {
        s.rollback();
        return { Outcome::NoChange, refusal, false };
    }

    uint64 rows = 0;
    if (!s.execf("INSERT INTO ah_cancel_return (listing_id, seller, itemid, stack, price, listed_at, state, created_at) "
                 "VALUES (%u, %u, %u, %u, %u, %u, 0, UNIX_TIMESTAMP())",
                 rq.listingId, rq.sellerId, (uint32)rq.itemId, (uint32)rq.stack, rq.price, st.rowDate))
        return { Outcome::NoChange, Reason::StatementFailed, false };
    if (!s.affected(&rows) || rows != 1)
    {
        s.rollback();
        return { Outcome::NoChange, Reason::RowCountMismatch, false };
    }

    if (!s.execf("DELETE FROM auction_house WHERE id = %u AND seller = %u AND sale = 0 AND buyer_name IS NULL AND itemid = %u AND stack = %u AND price = %u LIMIT 1",
                 rq.listingId, rq.sellerId, (uint32)rq.itemId, (uint32)rq.stack, rq.price))
        return { Outcome::NoChange, Reason::StatementFailed, false };
    if (!s.affected(&rows) || rows != 1)
    {
        s.rollback();
        return { Outcome::NoChange, Reason::RowCountMismatch, false };
    }

    switch (s.commit())
    {
    case SqlCommitResult::Committed:
        return { Outcome::Committed, Reason::None, false };
    case SqlCommitResult::NotAttempted:
        return { Outcome::NoChange, Reason::StatementFailed, false }; // COMMIT never sent
    case SqlCommitResult::Unknown:
        break;
    }

    // COMMIT may or may not be durable. Free the quarantined handle first so a
    // closed connection cannot keep locks, then ask a fresh session.
    s.close();
    m_unresolved[rq.listingId] = rq; // the immutable identity of the attempt that may be in flight
    return reconcileInternal(rq);
}

Result Repository::reconcile(const Request& rq)
{
    if (m_quarantined.count(rq.listingId)) return { Outcome::Inconsistent, Reason::PriorInconsistent, false };
    // While an attempt is unresolved only its original identity may reconcile it;
    // any other request is refused before touching the database or the guard.
    const auto guard = m_unresolved.find(rq.listingId);
    if (guard != m_unresolved.end() && !sameIdentity(guard->second, rq))
        return { Outcome::Unknown, Reason::RequestMismatch, false };
    return reconcileInternal(rq);
}

Result Repository::reconcileInternal(const Request& rq)
{
    // Without a definitive answer the listing stays (or becomes, after a restart or
    // repository recreation) unresolved, keeping the identity it was first guarded with.
    const auto blocked = [&]() {
        m_unresolved.emplace(rq.listingId, rq);
        return Result{ Outcome::Unknown, Reason::ReconcileBlocked, true };
    };
    Session s(m_factory ? m_factory() : nullptr);
    if (!s.begin()) return blocked();

    // Same admission rule as cancel(): never read or interpret rows of an
    // unsuitable schema. A failure is not an answer, so any guard is kept
    // (or established) exactly as for a blocked reconciliation.
    if (!admit(s).ok)
    {
        m_unresolved.emplace(rq.listingId, rq);
        return { Outcome::Unknown, Reason::SchemaNotAdmitted, true };
    }

    State st;
    if (!readState(s, rq.listingId, &st))
        return blocked(); // pending old session, timeout or loss

    // The locking reads succeeded, so no other transaction still holds either
    // key: what we see is final for the old session.
    Result result;
    if (st.entPresent && st.rowPresent)
    {
        m_unresolved.erase(rq.listingId);
        m_quarantined.insert(rq.listingId);
        s.rollback();
        return { Outcome::Inconsistent, Reason::IdentityConflict, true };
    }
    if (st.entPresent)
        result = entMatches(st, rq) ? Result{ Outcome::Committed, Reason::None, true }
                                    : Result{ Outcome::NoChange, Reason::IdentityConflict, true };
    else
    {
        const Reason refusal = refusalFor(st, rq);
        result = { Outcome::NoChange, refusal == Reason::None ? Reason::NotCommitted : refusal, true };
    }
    m_unresolved.erase(rq.listingId);
    s.rollback();
    return result;
}

AdmissionResult Repository::admitSchema()
{
    Session s(m_factory ? m_factory() : nullptr);
    if (!s.begin()) return { false, "no transactional session" };
    const AdmissionResult result = admit(s);
    s.rollback();
    return result;
}
}
