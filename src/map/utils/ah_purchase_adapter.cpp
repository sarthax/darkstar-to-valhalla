#include "ah_purchase_adapter.h"

#include "ah_cancel_consumer.h"
#include "ah_cancel_inventory_adapter.h"
#include "ah_purchase_repository.h"
#include "charutils.h"
#include "itemutils.h"
#include "../entities/charentity.h"
#include "../item_container.h"
#include "../items/item.h"
#include "../map.h"
#include "../packets/chat_message.h"
#include "../../common/showmsg.h"
#include "../../common/sql.h"

#include <thread>
#include <vector>

namespace ah_purchase
{
    namespace
    {
        std::thread::id g_mainThread;
        const char* const kTable = "ah_purchase_return";
        const uint32 kMaxBid = 2000000000u; // gil is a 32-bit signed quantity in UpdateItem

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

        CItem* gilOf(CCharEntity* c)
        {
            CItem* gil = c->getStorage(LOC_INVENTORY)->GetItem(0);
            return (gil && gil->isType(ITEM_CURRENCY)) ? gil : nullptr;
        }

        ah_cancel::ItemFacts factsFor(CCharEntity* c, uint16 itemId)
        {
            ah_cancel::ItemFacts f;
            CItem* item = itemutils::GetItemPointer(itemId);
            if (item)
            {
                f.templateFound = true;
                f.isCurrency = item->isType(ITEM_CURRENCY);
                f.isRare = (item->getFlag() & ITEM_FLAG_RARE) != 0;
                f.stackSize = item->getStackSize();
                f.alreadyOwned = f.isRare && charutils::HasItem(c, itemId);
            }
            f.freeSlots = c->getStorage(LOC_INVENTORY)->GetFreeSlotsCount();
            return f;
        }

        // Debit the buyer and add the item for one purchase obligation.
        class BuyerAdapter : public ah_cancel::InventoryAdapter
        {
        public:
            void bind(CCharEntity* c) { m_char = c; }

            ah_cancel::PrecheckCode precheck(const ah_cancel::GrantRequest& r) override { return check(r); }

            ah_cancel::GrantResult grant(const ah_cancel::GrantRequest& r) override
            {
                using namespace ah_cancel;
                if (check(r) != PrecheckCode::Ok) return { GrantOutcome::NotGranted, 0 }; // refused before any write
                CItem* gil = gilOf(m_char);
                const uint32 before = gil->getQuantity();
                // force = true removes the in-use early return, so a debit that did not take effect can only be a SQL failure.
                charutils::UpdateItem(m_char, LOC_INVENTORY, 0, -(int32)r.amount, true);
                if (gil->getQuantity() != before - r.amount) return { GrantOutcome::Unknown, 0 }; // lost ack possible: never assumed unwritten
                const uint8 slot = charutils::AddItem(m_char, LOC_INVENTORY, r.itemId, r.quantity, true);
                // The gil is already gone. A failed add after a passing precheck is an unknown SQL outcome (the row may exist), so the
                // debit is NOT refunded blindly; the obligation is recorded uncertain and is never repeated.
                if (slot == ERROR_SLOTID) return { GrantOutcome::Unknown, 0 };
                // AH-GIL-1: the seller is paid only on the strength of this answer, so read both writes back.
                if (!persisted(before - r.amount, slot, r)) return { GrantOutcome::Unknown, slot };
                return { GrantOutcome::Granted, slot };
            }
            // verify(): MyISAM char_inventory keeps no per-operation receipt -> Evidence::Unavailable (default).

        private:
            bool persisted(uint32 gilLeft, uint8 slot, const ah_cancel::GrantRequest& r)
            {
                if (Sql_Query(SqlHandle, "SELECT slot, itemId, quantity FROM char_inventory WHERE charid = %u AND location = 0 "
                                         "AND slot IN (0, %u)", r.charId, (uint32)slot) != SQL_SUCCESS)
                    return false;
                bool gil = false, item = false;
                while (Sql_NextRow(SqlHandle) == SQL_SUCCESS)
                {
                    const uint32 at = Sql_GetUIntData(SqlHandle, 0);
                    if (at == 0) gil = Sql_GetUIntData(SqlHandle, 2) == gilLeft;
                    else item = at == slot && Sql_GetUIntData(SqlHandle, 1) == r.itemId && Sql_GetUIntData(SqlHandle, 2) == r.quantity;
                }
                Sql_FreeResult(SqlHandle);
                return gil && item;
            }

            // The obligation may only be charged while its listing is still there and taken (a deleted seller removes it).
            bool reserved(uint32 listingId)
            {
                if (Sql_Query(SqlHandle, "SELECT 1 FROM auction_house WHERE id = %u AND buyer_name IS NOT NULL", listingId) != SQL_SUCCESS)
                    return false;
                const bool yes = Sql_NumRows(SqlHandle) == 1;
                Sql_FreeResult(SqlHandle);
                return yes;
            }

            ah_cancel::PrecheckCode check(const ah_cancel::GrantRequest& r)
            {
                using namespace ah_cancel;
                const bool authority = m_char && m_char->id == r.charId && std::this_thread::get_id() == g_mainThread;
                if (!authority) return PrecheckCode::NoAuthority;
                if (r.listingId != 0 && !reserved(r.listingId)) return PrecheckCode::NoAuthority;
                CItem* gil = gilOf(m_char);
                if (!gil || r.amount == 0 || r.amount > kMaxBid || gil->getQuantity() < r.amount) return PrecheckCode::NoAuthority; // not enough gil
                CItem* item = itemutils::GetItemPointer(r.itemId);
                const uint8 stack = (item && item->getStackSize() > 1 && r.quantity > 1) ? 1 : 0;
                return evaluate(factsFor(m_char, r.itemId), stack, r.quantity, true);
            }
            CCharEntity* m_char = nullptr;
        };

        BuyerAdapter&         adapter() { static BuyerAdapter a; return a; }
        Repository&           repository() { static Repository r(newHandle); return r; }
        ah_cancel::Consumer&  consumer() { static ah_cancel::Consumer c(newHandle, &adapter(), ah_cancel::Consumer::TokenSource(), kTable); return c; }

        struct Bind
        {
            explicit Bind(CCharEntity* c) { adapter().bind(c); }
            ~Bind() { adapter().bind(nullptr); }
        };

        ah_cancel::Delivery deliveryFor(uint32 listingId, uint32 buyerId, uint16 itemId, uint8 stack, uint32 amount)
        {
            ah_cancel::Delivery d;
            d.listingId = listingId; d.sellerId = buyerId; d.itemId = itemId; d.stack = stack; d.amount = amount;
            CItem* item = itemutils::GetItemPointer(itemId);
            d.stackSize = item ? item->getStackSize() : 0;
            return d;
        }
    }

    namespace
    {
        void tell(CCharEntity* c, const std::string& text)
        {
            c->pushPacket(new CChatMessagePacket(c, MESSAGE_SYSTEM_1, "Auction House: " + text));
        }

        // Truthful status of the buyer's most serious open obligation. Returns false when nothing is open. A failed read
        // counts as open (never invite a new bid when the state cannot be seen).
        bool reportOpen(CCharEntity* c)
        {
            if (Sql_Query(SqlHandle, "SELECT state, price FROM ah_purchase_return WHERE seller = %u AND state <> 3 ORDER BY state DESC LIMIT 1",
                          c->id) != SQL_SUCCESS)
                return false; // table unreadable: Repository::buy fails closed on the same condition
            if (Sql_NumRows(SqlHandle) == 0 || Sql_NextRow(SqlHandle) != SQL_SUCCESS)
            {
                Sql_FreeResult(SqlHandle);
                return false;
            }
            const uint32 state = Sql_GetUIntData(SqlHandle, 0);
            const uint32 price = Sql_GetUIntData(SqlHandle, 1);
            Sql_FreeResult(SqlHandle);
            const std::string gil = std::to_string(price);
            if (state == 0)
                tell(c, "an unfinished purchase of " + gil + " gil could not be completed or cancelled yet. It is retried when you next open the Auction House.");
            else if (state == 4)
                tell(c, "a purchase could not be confirmed and needs a GM (administrator). It will not complete by itself; bids are disabled.");
            else
                tell(c, "a purchase is still being checked. If it cannot be confirmed a GM must review it. Bids are disabled for now.");
            return true;
        }

        std::vector<uint32> listingIds(const char* query, uint32 charId)
        {
            std::vector<uint32> ids;
            if (Sql_Query(SqlHandle, query, charId) == SQL_SUCCESS)
            {
                while (Sql_NextRow(SqlHandle) == SQL_SUCCESS) ids.push_back((uint32)Sql_GetUIntData(SqlHandle, 0));
                Sql_FreeResult(SqlHandle);
            }
            return ids;
        }

        // Charge and deliver one reserved purchase, then pay the seller. Refusals before any write cancel the reservation.
        ah_cancel::DeliverResult complete(CCharEntity* PChar, const ah_cancel::Delivery& d)
        {
            const ah_cancel::DeliverResult done = consumer().deliver(d);
            using Code = ah_cancel::DeliverCode;
            if (done.code == Code::Granted || done.code == Code::AlreadyGranted)
            {
                if (repository().finalize(d.listingId) == Settle::Failed)
                    ShowError(CL_RED"ah_purchase: listing %u delivered but seller payment is still pending\n" CL_RESET, d.listingId);
            }
            else if ((done.code == Code::PrecheckRefused || done.code == Code::NotGranted) && repository().abort(d.listingId) == Settle::Done)
            {
                tell(PChar, "a purchase of " + std::to_string(d.amount) + " gil could not be completed and was cancelled. You were not charged.");
            }
            return done;
        }

        // Seller proceeds still pending (item delivered, listing still reserved), and reservations nobody came back for.
        // Both steps are compare-and-set InnoDB transactions, so any process may run them for any character.
        void settleMarket(uint32 charId)
        {
            for (uint32 id : listingIds("SELECT r.listing_id FROM ah_purchase_return r JOIN auction_house a ON a.id = r.listing_id "
                                        "WHERE r.state = 3 AND r.settled = 0 AND a.sale = 0 AND a.buyer_name IS NOT NULL AND (%u IN (0, r.seller, r.vendor)) LIMIT 24", charId))
                if (repository().finalize(id) == Settle::Failed)
                    ShowError(CL_RED"ah_purchase: listing %u delivered but seller payment is still pending\n" CL_RESET, id);
            for (uint32 id : listingIds("SELECT listing_id FROM ah_purchase_return WHERE state IN (0, 1) AND created_at < UNIX_TIMESTAMP() - 300 "
                                        "AND (%u IN (0, seller, vendor)) LIMIT 24", charId))
                if (repository().abort(id) == Settle::Done)
                    ShowWarning(CL_YELLOW"ah_purchase: listing %u reservation abandoned unpaid; listing restored\n" CL_RESET, id);
        }

        // Finish the buyer's own reservation: deliver and pay the seller, or, when it cannot be honoured, cancel it.
        void settleOwed(CCharEntity* PChar)
        {
            Bind bind(PChar);
            struct Owed { uint32 id; uint16 item; uint8 stack; uint32 bid; uint8 state; };
            std::vector<Owed> owed;
            if (Sql_Query(SqlHandle, "SELECT listing_id, itemid, stack, price, state FROM ah_purchase_return WHERE seller = %u AND state IN (0, 1, 2) "
                                     "AND (state = 0 OR updated_at < UNIX_TIMESTAMP() - 120) ORDER BY listing_id LIMIT 24", PChar->id) == SQL_SUCCESS)
            {
                while (Sql_NextRow(SqlHandle) == SQL_SUCCESS)
                    owed.push_back({ (uint32)Sql_GetUIntData(SqlHandle, 0), (uint16)Sql_GetUIntData(SqlHandle, 1), (uint8)Sql_GetUIntData(SqlHandle, 2),
                                     (uint32)Sql_GetUIntData(SqlHandle, 3), (uint8)Sql_GetUIntData(SqlHandle, 4) });
                Sql_FreeResult(SqlHandle);
            }
            for (const Owed& o : owed)
            {
                const ah_cancel::Delivery d = deliveryFor(o.id, PChar->id, o.item, o.stack, o.bid);
                if (o.state != 0) { consumer().recover(d, 120); continue; }
                complete(PChar, d);
            }
            settleMarket(PChar->id);
        }
    }

    void initIntegration() { g_mainThread = std::this_thread::get_id(); }

    BuyResult buyItem(CCharEntity* PChar, uint16 itemId, uint8 stack, uint32 bid)
    {
        if (!PChar || bid == 0 || bid > kMaxBid || stack > 1) return BuyResult::Refused;
        settleOwed(PChar); // an earlier purchase is completed first; while one stays open no new bid is taken
        if (reportOpen(PChar)) return BuyResult::NotComplete;
        Bind bind(PChar);

        const ah_cancel::Delivery delivery = deliveryFor(0, PChar->id, itemId, stack, bid);
        ah_cancel::GrantRequest probe;
        probe.charId = PChar->id; probe.itemId = itemId; probe.amount = bid;
        probe.quantity = stack ? delivery.stackSize : 1;
        if (probe.quantity == 0) return BuyResult::Refused;
        // Authoritative checks BEFORE anything is committed: gil, free slot, Rare, template. Same refusals as the legacy path.
        const ah_cancel::PrecheckCode pre = adapter().precheck(probe);
        if (pre == ah_cancel::PrecheckCode::NoFreeSlot || pre == ah_cancel::PrecheckCode::RareConflict) return BuyResult::RefusedInventory;
        if (pre != ah_cancel::PrecheckCode::Ok) return BuyResult::Refused;

        Request request;
        request.buyerId = PChar->id; request.buyerName = PChar->GetName(); request.itemId = itemId;
        request.stack = stack; request.bid = bid;

        Result sold = repository().buy(request);
        if (sold.outcome == Outcome::Unknown) sold = repository().reconcile(request, sold.listingId); // sanctioned resolution, never a replay
        if (sold.outcome == Outcome::Unknown || sold.outcome == Outcome::Inconsistent)
        {
            ShowError(CL_RED"ah_purchase: listing %u outcome unresolved (%d)\n" CL_RESET, sold.listingId, (int)sold.outcome);
            if (!reportOpen(PChar))
                tell(PChar, "your bid could not be confirmed. Check your inventory and gil before bidding again.");
            return BuyResult::NotComplete;
        }
        if (sold.outcome != Outcome::Committed) return BuyResult::Refused; // NoListing (underbid) or NoChange

        const ah_cancel::DeliverResult done = complete(PChar, deliveryFor(sold.listingId, PChar->id, itemId, stack, bid));
        if (done.code == ah_cancel::DeliverCode::Granted || done.code == ah_cancel::DeliverCode::AlreadyGranted) return BuyResult::Bought;
        ShowWarning(CL_YELLOW"ah_purchase: listing %u reserved at %u, not completed (code %d)\n" CL_RESET, sold.listingId, bid, (int)done.code);
        reportOpen(PChar); // says why it stays open; a cancelled reservation has already told the buyer
        return BuyResult::NotComplete;
    }

    void sweepBuyer(CCharEntity* PChar)
    {
        if (!map_config.ah_purchase_ledger) return;
        settleOwed(PChar);
        reportOpen(PChar);
    }

    void sweepMarket()
    {
        if (!map_config.ah_purchase_ledger) return;
        settleMarket(0);
    }
}
