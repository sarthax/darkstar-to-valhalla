#include "ah_cancel_inventory_adapter.h"

#include "ah_cancel_repository.h"
#include "charutils.h"
#include "itemutils.h"
#include "../entities/charentity.h"
#include "../item_container.h"
#include "../items/item.h"
#include "../map.h"
#include "../../common/showmsg.h"
#include "../../common/sql.h"

#include <thread>
#include <vector>

namespace ah_cancel
{
    namespace
    {
        std::thread::id g_mainThread;

        Sql_t* newHandle()
        {
            Sql_t* handle = Sql_MallocManaged();
            if (handle && Sql_Connect(handle, map_config.mysql_login.c_str(), map_config.mysql_password.c_str(), map_config.mysql_host.c_str(),
                                      map_config.mysql_port, map_config.mysql_database.c_str()) != SQL_SUCCESS)
            {
                Sql_Free(handle);
                return nullptr;
            }
            return handle;
        }

        uint32 stackQuantity(uint8 stack, uint32 stackSize) { return stack ? stackSize : 1; }

        ItemFacts factsFor(CCharEntity* PChar, uint16 itemId)
        {
            ItemFacts f;
            CItem* item = itemutils::GetItemPointer(itemId);
            if (item)
            {
                f.templateFound = true;
                f.isCurrency = item->isType(ITEM_CURRENCY);
                f.isRare = (item->getFlag() & ITEM_FLAG_RARE) != 0;
                f.stackSize = item->getStackSize();
                f.alreadyOwned = f.isRare && charutils::HasItem(PChar, itemId);
            }
            f.freeSlots = PChar->getStorage(LOC_INVENTORY)->GetFreeSlotsCount();
            return f;
        }

        // Adapter bound to the character whose packet is being handled.
        class CharInventoryAdapter : public InventoryAdapter
        {
        public:
            void bind(CCharEntity* PChar) { m_char = PChar; }

            PrecheckCode precheck(const GrantRequest& r) override { return check(r); }

            GrantResult grant(const GrantRequest& r) override
            {
                if (check(r) != PrecheckCode::Ok) return { GrantOutcome::NotGranted, 0 }; // refused before any write
                const uint8 slot = charutils::AddItem(m_char, LOC_INVENTORY, r.itemId, r.quantity, true);
                // After a passing precheck on the main thread the only failure left is the SQL insert, whose
                // outcome is unknown (it may have been applied). It must never be reported as NotGranted.
                if (slot == ERROR_SLOTID) return { GrantOutcome::Unknown, 0 };
                return { GrantOutcome::Granted, slot };
            }
            // verify(): no durable operation receipt exists in MyISAM char_inventory -> Evidence::Unavailable (default).

        private:
            PrecheckCode check(const GrantRequest& r)
            {
                const bool authority = m_char && m_char->id == r.charId && std::this_thread::get_id() == g_mainThread;
                if (!authority) return PrecheckCode::NoAuthority;
                CItem* item = itemutils::GetItemPointer(r.itemId);
                const uint8 stack = (item && item->getStackSize() > 1 && r.quantity > 1) ? 1 : 0;
                return evaluate(factsFor(m_char, r.itemId), stack, r.quantity, true);
            }
            CCharEntity* m_char = nullptr;
        };

        CharInventoryAdapter& adapter() { static CharInventoryAdapter a; return a; }
        Repository&           repository() { static Repository r(newHandle); return r; }
        Consumer&             consumer() { static Consumer c(newHandle, &adapter()); return c; }

        struct Bind
        {
            explicit Bind(CCharEntity* c) { adapter().bind(c); }
            ~Bind() { adapter().bind(nullptr); }
        };

        Delivery deliveryFor(uint32 listingId, uint32 sellerId, uint16 itemId, uint8 stack)
        {
            Delivery d;
            d.listingId = listingId; d.sellerId = sellerId; d.itemId = itemId; d.stack = stack;
            CItem* item = itemutils::GetItemPointer(itemId);
            d.stackSize = item ? item->getStackSize() : 0;
            return d;
        }
    }

    void initIntegration() { g_mainThread = std::this_thread::get_id(); }

    CancelResult cancelListing(CCharEntity* PChar, const AuctionHistory_t& listing)
    {
        if (listing.listingId == 0) return CancelResult::Refused;
        Bind bind(PChar);

        const Delivery delivery = deliveryFor(listing.listingId, PChar->id, listing.itemid, listing.stack);
        GrantRequest probe;
        probe.listingId = listing.listingId; probe.charId = PChar->id; probe.itemId = listing.itemid;
        probe.quantity = stackQuantity(listing.stack, delivery.stackSize);
        // Same refusal as the legacy path (full bag, Rare duplicate): the listing stays posted, nothing changes.
        if (adapter().precheck(probe) != PrecheckCode::Ok) return CancelResult::Refused;

        Request request;
        request.listingId = listing.listingId; request.sellerId = PChar->id; request.itemId = listing.itemid;
        request.stack = listing.stack; request.price = listing.price;

        Result cancelled = repository().cancel(request);
        if (cancelled.outcome == Outcome::Unknown) cancelled = repository().reconcile(request); // sanctioned resolution, never a replay
        if (cancelled.outcome == Outcome::Unknown || cancelled.outcome == Outcome::Inconsistent)
        {
            ShowError(CL_RED"ah_cancel: listing %u outcome unresolved (%d)\n" CL_RESET, listing.listingId, (int)cancelled.outcome);
            return CancelResult::Unresolved; // the listing may be gone; a later sweep or reconcile settles it
        }
        if (cancelled.outcome == Outcome::NoChange) return CancelResult::Refused;
        // A repeat of an earlier cancel (second click, stale history): never report a fresh return; the sweep delivers.
        if (cancelled.outcome == Outcome::AlreadyCancelled) return CancelResult::Pending;

        const DeliverResult delivered = consumer().deliver(delivery);
        if (delivered.code == DeliverCode::Granted || delivered.code == DeliverCode::AlreadyGranted) return CancelResult::Returned;
        ShowWarning(CL_YELLOW"ah_cancel: listing %u removed, return pending (code %d)\n" CL_RESET, listing.listingId, (int)delivered.code);
        return CancelResult::Pending;
    }

    void sweepSeller(CCharEntity* PChar)
    {
        if (!map_config.ah_cancel_ledger) return;
        Bind bind(PChar);
        struct Owed { uint32 id; uint16 item; uint8 stack; uint8 state; };
        std::vector<Owed> owed;
        {
            // Read-only listing of owed rows on the main (legacy, non-managed) connection; every mutation goes through the consumer.
            if (Sql_Query(SqlHandle, "SELECT listing_id, itemid, stack, state FROM ah_cancel_return WHERE seller = %u AND state IN (0, 1, 2) "
                                     "AND (state = 0 OR updated_at < UNIX_TIMESTAMP() - 120) ORDER BY listing_id LIMIT 24", PChar->id) == SQL_SUCCESS)
            {
                while (Sql_NextRow(SqlHandle) == SQL_SUCCESS)
                    owed.push_back({ (uint32)Sql_GetUIntData(SqlHandle, 0), (uint16)Sql_GetUIntData(SqlHandle, 1), (uint8)Sql_GetUIntData(SqlHandle, 2), (uint8)Sql_GetUIntData(SqlHandle, 3) });
                Sql_FreeResult(SqlHandle);
            }
        }
        for (const Owed& o : owed)
        {
            const Delivery d = deliveryFor(o.id, PChar->id, o.item, o.stack);
            if (o.state != 0) { consumer().recover(d, 120); continue; } // dead claim released (state 1) or dead attempt quarantined (state 2); never granted here
            consumer().deliver(d);
        }
    }
}
