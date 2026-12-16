// AH-BUY-1: atomic auction purchase claim.
//
// ONE InnoDB transaction on a dedicated managed SQL handle (AH-TXN-1A): lock the lowest-priced eligible unsold listing
// (price <= bid, oldest first on ties), mark it sold at the BID (sale = bid; the asking price stays in `price`), and
// record the durable purchase obligation in ah_purchase_return. The sale trigger credits the seller with the bid in the
// same statement. This module never touches inventory, gil, packets or characters: the buyer's debit and the item grant
// are performed later by the obligation consumer through the inventory adapter. A sale therefore cannot exist without
// its obligation, and purchase, cancel and expiry all claim the listing through the same row lock and the conditional
// buyer_name IS NULL AND sale = 0 predicate.
#pragma once

#include "../../common/sql.h"

#include <functional>
#include <map>
#include <string>

namespace ah_purchase
{
    struct Request
    {
        uint32      buyerId = 0;
        std::string buyerName;   // letters/digits only (character name); anything else is refused
        uint16      itemId = 0;
        uint8       stack = 0;   // 0 single item, 1 full stack
        uint32      bid = 0;     // client-submitted bid: the transaction price (must be > 0)
    };

    enum class Outcome
    {
        Committed,    // listing sold at the bid and obligation recorded, commit confirmed
        NoListing,    // no eligible unsold listing at or below the bid; nothing changed
        NoChange,     // definitely nothing committed (invalid request, schema, statement failure)
        Unknown,      // COMMIT outcome unresolved; do not retry, call reconcile()
        Inconsistent  // invariant violated
    };

    enum class Reason
    {
        None, InvalidRequest, SchemaNotAdmitted, TransactionUnavailable, StatementFailed, RowCountMismatch,
        NotCommitted, ReconcileBlocked, PriorOutcomeUnresolved,
        OpenObligation // the buyer still has a purchase that is not completed (any state but granted): no new bid (AH-BUY-2)
    };

    struct Result
    {
        Outcome outcome = Outcome::NoChange;
        Reason  reason = Reason::None;
        uint32  listingId = 0;
        uint32  asking = 0;
        uint32  vendorId = 0;
        bool    reconciled = false;
    };

    struct Admission { bool ok = false; std::string detail; };
    enum class Settle { Done, Nothing, Failed }; // Nothing: the row is not in a state this step may act on
    using HandleFactory = std::function<Sql_t*()>;

    class Repository
    {
    public:
        explicit Repository(HandleFactory factory);
        // One atomic attempt. Never retries or replays on its own.
        Result buy(const Request& request);
        // Resolve a previous Unknown from a fresh session: Committed only if the obligation row exists with the same
        // buyer and bid; NotCommitted only if neither the obligation nor a sale by this buyer exists and the listing
        // is provably unsold. Anything else stays Unknown.
        Result reconcile(const Request& request, uint32 listingId);
        Admission admitSchema();
        // AH-GIL-1: pay the seller for one DELIVERED purchase (obligation state 3, listing still reserved). The sale and
        // the trigger's proceeds commit together; guarded by sale = 0, so it is safe to repeat.
        Settle finalize(uint32 listingId);
        // AH-GIL-1: cancel a reservation that was never attempted (obligation state 0 or 1, listing unsold): restore the
        // listing and keep an audit row. No gil, item or proceeds moved, so nothing is refunded. Safe to repeat.
        Settle abort(uint32 listingId);
        bool unresolved(uint32 listingId) const { return m_unresolved.count(listingId) != 0; }

    private:
        HandleFactory            m_factory;
        std::map<uint32, Request> m_unresolved;
    };
}
