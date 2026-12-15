// AH-TXN-1C-R2: server-only inventory adapter and cancel integration for the ledger-based cancellation path.
// Enabled only with the map config switch ah_cancel_ledger = 1; otherwise the legacy delete-then-AddItem path runs.
// Authority: every call is made on the map main thread from the seller's own packet handler (the character is online,
// attached to the session and not zoning). The adapter is bound to that character for the duration of the call.
#pragma once

#include "../../common/cbasetypes.h"
#include "ah_cancel_consumer.h"

class CCharEntity;
struct AuctionHistory_t;

namespace ah_cancel
{
    // Pure decision used by precheck and grant (kept free of server types so it can be tested offline).
    struct ItemFacts
    {
        bool   templateFound = false;
        bool   isCurrency = false;
        bool   isRare = false;
        bool   alreadyOwned = false;  // Rare duplicate check result
        uint32 stackSize = 1;
        uint32 freeSlots = 0;
    };
    inline PrecheckCode evaluate(const ItemFacts& f, uint8 stack, uint32 quantity, bool authority)
    {
        if (!authority) return PrecheckCode::NoAuthority;
        if (!f.templateFound || f.isCurrency) return PrecheckCode::ItemInvalid;
        if (quantity == 0 || (stack == 0 && quantity != 1) || (stack != 0 && (quantity > f.stackSize || f.stackSize < 2))) return PrecheckCode::QuantityInvalid;
        if (f.freeSlots == 0) return PrecheckCode::NoFreeSlot;
        if (f.alreadyOwned) return PrecheckCode::RareConflict;
        return PrecheckCode::Ok;
    }

    // Records the main thread (called once from do_init).
    void initIntegration();

    enum class CancelResult
    {
        Returned,   // listing removed and the item is in the seller's inventory
        Pending,    // listing removed, obligation durable, item will be granted by a later sweep
        Refused,    // nothing changed (precheck refusal, schema not admitted, sold, wrong tuple, SQL trouble)
        Unresolved, // the cancel's commit outcome is unknown; the listing may or may not be gone
    };

    // Cancels one of the seller's listings through the qualified repository and the consumer.
    CancelResult cancelListing(CCharEntity* PChar, const AuctionHistory_t& listing);

    // Grants obligations still owed to this seller (state 0) and releases their stale claims. Called from the
    // seller's own AH history request, never from a timer.
    void sweepSeller(CCharEntity* PChar);
}
