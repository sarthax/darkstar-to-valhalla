// AH-TXN-1B: isolated atomic auction-cancellation repository (proof of concept).
//
// Deleting one exact unsold InnoDB auction_house listing and recording a durable
// item-return OBLIGATION (a row in ah_cancel_return) happen in ONE transaction on
// a dedicated managed SQL handle (AH-TXN-1A). The obligation is NOT an inventory
// grant: this module never grants items, never touches inventory, gil,
// delivery storage, packets or triggers, and is not wired into any gameplay handler.
// Nothing here claims end-to-end exactly-once return of the item.
#pragma once

#include "../../common/sql.h"

#include <functional>
#include <map>
#include <set>
#include <string>

namespace ah_cancel
{
    // The listing as displayed to the client (page cache identity + tuple).
    struct Request
    {
        uint32 listingId = 0;
        uint32 sellerId = 0;
        uint16 itemId = 0;
        uint8  stack = 0;
        uint32 price = 0;
    };

    enum class Outcome
    {
        Committed,        // listing deleted and obligation recorded, commit confirmed
        AlreadyCancelled, // obligation already exists with the same identity; this call changed nothing
        NoChange,         // definitely nothing committed by this operation
        Unknown,          // COMMIT outcome unresolved; do not retry, call reconcile() later
        Inconsistent      // invariant violated; this listing is quarantined in this process
    };

    enum class Reason
    {
        None,
        NotFound,
        WrongSeller,
        Sold,
        TupleMismatch,
        IdentityConflict,
        RowCountMismatch,
        StatementFailed,
        TransactionUnavailable,
        NotCommitted,           // reconciliation proved the old session did not commit
        PriorOutcomeUnresolved, // an earlier attempt for this listing is still Unknown
        PriorInconsistent,      // this listing was quarantined earlier
        ReconcileBlocked,       // fresh session could not get a definitive answer (locks/connection)
        SchemaNotAdmitted,      // schema admission failed before any mutation
        RequestMismatch         // request differs from the unresolved original identity
    };

    struct Result
    {
        Outcome outcome = Outcome::NoChange;
        Reason  reason = Reason::None;
        bool    reconciled = false; // outcome established by a fresh-session reconciliation
    };

    struct AdmissionResult
    {
        bool        ok = false;
        std::string detail;
    };

    // Returns a connected, dedicated managed handle (Sql_MallocManaged + Sql_Connect)
    // or nullptr. The repository owns every handle it receives and frees it
    // before returning; it never reuses a handle across operations.
    using HandleFactory = std::function<Sql_t*()>;

    class Repository
    {
    public:
        explicit Repository(HandleFactory factory);

        // One atomic attempt. Never retries or replays on its own.
        Result cancel(const Request& request);

        // Resolve a previous Unknown (or answer after a restart) from a fresh
        // verified session. A definitive answer needs the row/entitlement locks,
        // so a still-pending old session yields Unknown/ReconcileBlocked and
        // (re)establishes the unresolved guard for this listing. While a guard
        // exists only the original request identity may reconcile it.
        Result reconcile(const Request& request);

        // Read-only schema admission: both tables InnoDB, primary keys exactly
        // auction_house(id) and ah_cancel_return(listing_id), required columns
        // exist. cancel() runs the same check before it mutates anything.
        AdmissionResult admitSchema();

        bool unresolved(uint32 listingId) const { return m_unresolved.count(listingId) != 0; }
        bool quarantined(uint32 listingId) const { return m_quarantined.count(listingId) != 0; }

    private:
        Result reconcileInternal(const Request& request);

        HandleFactory     m_factory;
        std::map<uint32, Request> m_unresolved; // original identity; process-local, re-established by a failed reconcile()
        std::set<uint32>  m_quarantined; // process-local; re-detected from data
    };
}
