#ifndef DSP_AUCTION_DISPLAY_H
#define DSP_AUCTION_DISPLAY_H

#include <algorithm>
#include <array>
#include <string>
#include <vector>

#include "packets/auction_house.h"

namespace auction_display
{
constexpr size_t PageSize = 6;
constexpr size_t NativeSlots = 7;

struct Listing
{
    uint32 id;
    uint16 item;
    uint32 price;
    uint8 stack;
};

enum class Request { Legacy, Open, Replay, Probe, Refuse };

inline Request classify(bool enabled, uint8 action, uint8 slot)
{
    if (!enabled)
        return Request::Legacy;

    switch (action)
    {
        case 0x05: return Request::Open;
        case 0x0A: return Request::Replay;
        case 0x0D: return slot < NativeSlots ? Request::Probe : Request::Refuse;
        default: return Request::Refuse;
    }
}

enum class Navigation { Stay, Next, Previous };

struct Page
{
    size_t index = 0;
    size_t count = 0;
    size_t total = 0;
    Navigation pending = Navigation::Stay;
    bool ready = false;
    std::array<Listing, PageSize> rows{};

    void refresh(std::vector<Listing>& listings)
    {
        std::sort(listings.begin(), listings.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
        total = listings.size();
        count = total / PageSize + (total % PageSize != 0);
        if (index >= count)
            index = 0;
        else if (ready && pending == Navigation::Next)
            index = (index + 1) % count;
        else if (ready && pending == Navigation::Previous)
            index = index == 0 ? count - 1 : index - 1;

        const size_t start = index * PageSize;
        rows = {};
        std::copy_n(listings.begin() + start, std::min<size_t>(PageSize, total - start), rows.begin());
        pending = Navigation::Stay;
        ready = true;
    }

    const Listing* at(size_t slot) const
    {
        return slot < rows.size() && rows[slot].id != 0 ? &rows[slot] : nullptr;
    }
};

// Match the native parcel in CAuctionHousePacket; listing ids never go on the wire.
inline CBasicPacket* parcel(uint8 action, size_t slot, uint8 result, const Page& page, const char* seller = nullptr)
{
    if (slot >= NativeSlots)
        return nullptr;

    auto* packet = new CBasicPacket();
    packet->id(0x04C);
    packet->length(60);
    packet->ref<uint8>(0x04) = action;
    packet->ref<uint8>(0x05) = static_cast<uint8>(slot);
    packet->ref<uint8>(0x06) = result;

    if (const auto* listing = page.at(slot))
    {
        packet->ref<uint8>(0x14) = 0x03;
        packet->ref<uint8>(0x16) = 0x01;
        if (seller != nullptr)
            memcpy((*packet)[0x18], seller, std::min<size_t>(strlen(seller), 16));
        packet->ref<uint16>(0x28) = listing->item;
        packet->ref<uint8>(0x2A) = 1 - listing->stack;
        packet->ref<uint8>(0x2B) = 0x02;
        packet->ref<uint32>(0x2C) = listing->price;
        packet->ref<uint8>(0x30) = AUCTION_ID;
    }
    return packet;
}
} // namespace auction_display

#endif
