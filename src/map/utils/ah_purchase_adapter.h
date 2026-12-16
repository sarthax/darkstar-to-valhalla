// AH-BUY-1: server-only purchase integration. Enabled only with the map config switch ah_purchase_ledger = 1;
// otherwise the legacy buy path runs. Every call is made on the map main thread from the buyer's own packet handler.
//
// Sequence: validate (authoritative gil, item, capacity, Rare) -> ah_purchase::Repository::buy (sale + durable
// obligation in ONE InnoDB transaction) -> ah_cancel::Consumer on ah_purchase_return (claim, durable attempt, grant)
// where the grant debits the buyer's gil and adds the item. The two inventory writes are MyISAM and cannot be made
// atomic with the sale; any ambiguous grant is recorded UNCERTAIN and never repeated.
#pragma once

#include "../../common/cbasetypes.h"

class CCharEntity;

namespace ah_purchase
{
    void initIntegration(); // records the main thread (called once from do_init)

    enum class BuyResult
    {
        Bought,           // sold at the bid, gil debited and item in the inventory, obligation recorded as granted
        NotComplete,      // a purchase (this one or an earlier one) is open; the buyer has been told its real status
        RefusedInventory, // nothing changed: bag full or Rare item already owned
        Refused           // nothing changed (no listing at or below the bid, validation, schema, SQL trouble)
    };

    // bid is the client-submitted transaction price; stack = 1 for a full stack, 0 for a single item.
    BuyResult buyItem(CCharEntity* PChar, uint16 itemId, uint8 stack, uint32 bid);

    // Grants obligations still owed to this buyer, releases their stale claims and tells the buyer what remains open
    // (called when the buyer enters a zone and when the buyer opens the AH).
    void sweepMarket(); // AH-GIL-1: startup settlement of pending proceeds and abandoned reservations
    void sweepBuyer(CCharEntity* PChar);
}
