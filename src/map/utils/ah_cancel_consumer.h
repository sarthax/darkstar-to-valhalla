// AH-TXN-1C: standalone consumer of the AH-TXN-1B return obligation (ah_cancel_return).
//
// It moves one obligation to a terminal state through an abstract InventoryAdapter. It contains no
// gameplay, inventory, packet or delivery-box code and is not wired into any handler. Every state
// transition is a compare-and-set on (state, claim_token) in its own InnoDB transaction on a dedicated
// managed SQL handle (AH-TXN-1A).
//
// Rules: a grant is only attempted after a durable, confirmed claim AND a durable, confirmed "attempt"
// record; an uncertain grant is never repeated automatically; grant_slot is diagnostic evidence only.
#pragma once

#include "../../common/sql.h"

#include <cstdint>
#include <functional>
#include <map>
#include <string>

namespace ah_cancel
{
    // What the entitlement must look like and how many items are owed (caller supplies the item stack size).
    struct Delivery
    {
        uint32 listingId = 0;
        uint32 sellerId = 0;   // character that receives the item
        uint16 itemId = 0;
        uint8  stack = 0;
        uint32 stackSize = 0;  // required when stack != 0; quantity = stack ? stackSize : 1 (legacy rule)
        uint32 amount = 0;     // gil the grant must also debit (purchase obligations); 0 for cancel returns
    };

    struct GrantRequest
    {
        uint32   listingId = 0;
        uint32   charId = 0;
        uint16   itemId = 0;
        uint32   quantity = 0;
        uint32   amount = 0;     // gil to debit together with the item (0 = none)
        uint64_t claimToken = 0; // identifies this operation; the adapter must not treat it as proof of anything
    };

    // Precheck refusals. A precheck is NOT a reservation: it only avoids claiming an obligation that obviously
    // cannot be granted now. The adapter must repeat every check inside grant().
    enum class PrecheckCode { Ok, ItemInvalid, QuantityInvalid, NoFreeSlot, RareConflict, NoAuthority };

    // Operation-specific evidence about a PRIOR attempt, supplied by the adapter (e.g. its own durable receipt keyed by
    // GrantRequest::claimToken). It must never be inferred from an inventory tuple or a slot: identical items, slot
    // reuse and consumption make that unsound. Unavailable is the default and means "cannot tell".
    enum class Evidence
    {
        Proven,       // this operation's grant is durably confirmed
        ProvenAbsent, // positively proven that this operation wrote nothing and can no longer write late
        Unavailable
    };

    // Adapter contract (production adapter is a later, separately authorized slice):
    //  precheck   item template, quantity, free slot, Rare, character/session authority; not a reservation
    //  grant      MUST run under exclusive serialized authority over the character's inventory and revalidate
    //             immediately before the effect; the consumer never predicts the slot
    //    Granted    only after the inventory write is complete and confirmed
    //    NotGranted only when it is certain nothing was written and nothing can be written late
    //    Unknown    everything else (lost acknowledgement, partial or unverifiable write, generic error)
    //  verify     operation-specific evidence for recovery (default Unavailable)
    // The adapter must not throw in production; the consumer does not catch.
    enum class GrantOutcome { Granted, NotGranted, Unknown };
    struct GrantResult
    {
        GrantOutcome outcome = GrantOutcome::Unknown;
        uint32       slot = 0; // diagnostic only
    };
    class InventoryAdapter
    {
    public:
        virtual ~InventoryAdapter() {}
        virtual PrecheckCode precheck(const GrantRequest& request) = 0; // request.claimToken is 0 here
        virtual GrantResult grant(const GrantRequest& request) = 0;
        virtual Evidence verify(const GrantRequest&) { return Evidence::Unavailable; }
    };

    enum class DeliverCode
    {
        Granted,            // confirmed grant, recorded (state 3)
        AlreadyGranted,     // state 3 already; adapter not called
        GrantedUnrecorded,  // adapter confirmed the grant but state 3 could not be confirmed; never granted again
        NotGranted,         // definitively no write; claim released (state 0), may be retried later
        NotGrantedUnreleased, // definitively no write but the release is unconfirmed; recovery will mark it uncertain
        Uncertain,          // adapter outcome unknown; state 4 (or 2, to become 4); never regranted automatically
        Busy,               // another consumer owns it (state 1 or 2); adapter not called
        Blocked,            // state 4: operator resolution required; adapter not called
        ClaimLost,          // lost the claim race or the claim was released; adapter not called
        ClaimUnknown,       // claim commit unresolved (even if a later read shows it): adapter not called, recover() decides
        AttemptUnconfirmed, // attempt record unresolved/unconfirmed; adapter not called
        PrecheckRefused,    // adapter precheck refused; nothing was written
        NotFound,           // no obligation for this listing
        IdentityMismatch,   // request disagrees with the obligation's immutable snapshot
        InvalidRequest,
        SchemaNotAdmitted,
        TransactionUnavailable,
        StatementFailed
    };

    struct DeliverResult
    {
        DeliverCode code = DeliverCode::StatementFailed;
        uint8       state = 0;       // last state observed or written (diagnostic)
        uint64_t    claimToken = 0;  // token of the claim involved, 0 if none
        uint32      slot = 0;        // diagnostic
        PrecheckCode precheck = PrecheckCode::Ok;
        bool        reconciled = false; // answer came from a fresh-session read after an unresolved COMMIT
    };

    enum class RecoverCode
    {
        Nothing,               // state 0 or 3
        ReleasedClaim,         // state 1: the adapter was never called -> 0
        MarkedUncertain,       // state 2 without usable evidence -> 4 (quarantined)
        CompletedFromEvidence, // state 2, adapter proved this operation's grant -> 3
        ReleasedProvenAbsent,  // state 2, adapter positively proved no write and no late write -> 0
        AlreadyUncertain,
        TooYoung,
        Completed,             // an in-process unrecorded grant was recorded (state 3)
        IdentityMismatch,
        NotFound,
        Failed
    };

    struct Snapshot
    {
        bool     found = false;
        uint32   seller = 0, itemId = 0, stack = 0;
        uint8    state = 0;
        uint64_t claimToken = 0;
        uint32   slot = 0;
        uint32   ageSeconds = 0; // since the last consumer transition
    };

    struct ConsumerAdmission { bool ok = false; std::string detail; };

    class Consumer
    {
    public:
        using HandleFactory = std::function<Sql_t*()>;
        using TokenSource = std::function<uint64_t()>;

        // factory returns a NEW managed handle (Sql_MallocManaged + Sql_Connect) per call; ownership passes in.
        // table: the obligation table (same columns); default is the cancel-return table. Purchases use their own table.
        Consumer(HandleFactory factory, InventoryAdapter* adapter, TokenSource tokens = TokenSource(), std::string table = std::string());

        DeliverResult deliver(const Delivery& delivery);
        // Never grants. Releases an aged state-1 claim; for an aged state-2 attempt asks the adapter for
        // operation-specific evidence: Proven -> 3, ProvenAbsent -> 0, Unavailable -> 4 (quarantine).
        // There is intentionally no operator mutation API in this slice; state 4 is only read via inspect().
        RecoverCode recover(const Delivery& delivery, uint32 minAgeSeconds);
        Snapshot inspect(uint32 listingId);
        ConsumerAdmission admitSchema();

        bool pendingRecord(uint32 listingId) const { return m_pending.count(listingId) != 0; }

    private:
        bool completePending(uint32 listingId);
        struct Pending { uint64_t token; uint32 slot; uint32 seller; uint32 item; };
        HandleFactory                 m_factory;
        InventoryAdapter*             m_adapter;
        TokenSource                   m_tokens;
        std::string                   m_table;
        std::map<uint32, Pending>     m_pending; // adapter confirmed, record unconfirmed (process-local; durable state stays 2)
    };
}
