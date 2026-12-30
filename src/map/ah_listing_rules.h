#ifndef _AH_LISTING_RULES_H
#define _AH_LISTING_RULES_H

// AH-SELL-1: what a listing request must satisfy before anything is written. Pure, so it can be tested offline.
#include <cstdint>

namespace ah_listing
{
    constexpr uint32_t MaxPrice = 999999999u;

    struct Facts
    {
        bool     present = false;       // an item really is in the named inventory slot
        uint8_t  slot = 0;              // slot 0 holds gil and is never listable
        bool     currency = false;
        bool     locked = false;        // equipped or otherwise locked
        bool     noAuction = false;
        uint32_t reserved = 0;          // quantity held by an open trade or synthesis
        uint32_t quantity = 0;
        uint32_t stackSize = 0;
        uint16_t itemId = 0;
        bool     asked = false;         // a commission request named an item for this slot
        uint16_t askedItemId = 0;
    };

    enum class Refusal { None, NoItem, Currency, Locked, NotAuctionable, Reserved, ItemChanged, Price, Quantity };

    inline Refusal check(const Facts& f, uint32_t price, bool stack)
    {
        if (!f.present) return Refusal::NoItem;
        if (f.slot == 0 || f.currency || f.itemId == 0 || f.itemId == 0xFFFF) return Refusal::Currency;
        if (f.locked) return Refusal::Locked;
        if (f.noAuction) return Refusal::NotAuctionable;
        if (f.reserved != 0) return Refusal::Reserved;
        if (f.asked && f.askedItemId != f.itemId) return Refusal::ItemChanged;
        if (price == 0 || price > MaxPrice) return Refusal::Price;
        if (stack ? (f.stackSize <= 1 || f.quantity != f.stackSize) : f.quantity < 1) return Refusal::Quantity;
        return Refusal::None;
    }
}

#endif
