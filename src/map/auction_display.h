#ifndef DSP_AUCTION_DISPLAY_H
#define DSP_AUCTION_DISPLAY_H

#include <algorithm>
#include <array>
#include <string>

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

struct PageResult
{
    size_t total = 0;
    size_t offset = 0;
    std::array<Listing, PageSize> rows{};
};

enum class Request { Legacy, Open, Replay, Probe, Cancel, Refuse };

inline bool experimentalMutation(bool pages, bool writable, uint8 action)
{
    return pages && writable &&
        (action == 0x04 || action == 0x0B || action == 0x0C || action == 0x0E);
}

inline Request classify(bool enabled, uint8 action, uint8 slot)
{
    if (!enabled)
        return Request::Legacy;

    switch (action)
    {
        case 0x05: return Request::Open;
        case 0x0A: return Request::Replay;
        case 0x0D: return slot < NativeSlots ? Request::Probe : Request::Refuse;
        case 0x0C: return slot < NativeSlots ? Request::Cancel : Request::Refuse;
        default: return Request::Refuse;
    }
}

enum class Navigation { Stay, Next, Previous, Jump };

inline size_t navigationTarget(Navigation pending, size_t current, size_t target, size_t pageCount)
{
    if (pageCount == 0)
        return 0;
    const size_t boundedCurrent = std::min(current, pageCount - 1);
    switch (pending)
    {
        case Navigation::Next: return (boundedCurrent + 1) % pageCount;
        case Navigation::Previous: return boundedCurrent == 0 ? pageCount - 1 : boundedCurrent - 1;
        case Navigation::Jump: return std::min(target, pageCount - 1);
        case Navigation::Stay: return boundedCurrent;
    }
    return 0;
}

constexpr int NotPageCommand = -1;
constexpr uint32 RefreshCooldownMs = 1500;

// "!ahpage N": returns N (1-based, capped at 9999), 0 if N is missing or
// invalid, or NotPageCommand if the text is some other chat line.
inline int parsePageCommand(const char* text, size_t length)
{
    if (text == nullptr)
        return 0;
    const char* end = std::find(text, text + length, '\0');
    const std::string line(text, end);
    if (line.compare(0, 7, "!ahpage") != 0)
        return NotPageCommand;
    if (line.size() > 7 && line[7] != ' ')
        return line.compare(0, 8, "!ahpage ") == 0 ? 0 : NotPageCommand;

    const size_t first = line.find_first_not_of(' ', 7);
    if (first == std::string::npos)
        return 0;
    const size_t last = line.find_last_not_of(' ');
    const std::string number = line.substr(first, last - first + 1);
    if (number.find_first_not_of("0123456789") != std::string::npos)
        return 0;

    int page = 0;
    for (const char digit : number)
        page = std::min(page * 10 + (digit - '0'), 9999);
    return page;
}

struct Page
{
    size_t index = 0;
    size_t count = 0;
    size_t total = 0;
    Navigation pending = Navigation::Stay;
    size_t target = 0; // zero-based page requested by Navigation::Jump
    bool ready = false;
    bool dirty = false;
    bool pageChanged = false;
    bool cancelArmed = false;
    uint32 armedListingId = 0;
    std::array<Listing, PageSize> rows{};

    void refresh(const PageResult& result)
    {
        const size_t oldIndex = index;
        pageChanged = false;
        const Navigation action = pending;
        total = result.total;
        count = total / PageSize + (total % PageSize != 0);
        index = navigationTarget(action, ready ? oldIndex : 0, target, count);
        pageChanged = ready && oldIndex != index;

        const size_t start = index * PageSize;
        rows = result.offset == start ? result.rows : std::array<Listing, PageSize>{};
        pending = Navigation::Stay;
        ready = true;
        dirty = false;
        cancelArmed = false;
        armedListingId = 0;
    }

    bool invalidate(size_t slot, uint32 listingId)
    {
        if (slot >= PageSize || rows[slot].id == 0 || rows[slot].id != listingId)
            return false;
        rows[slot] = {};
        cancelArmed = false;
        armedListingId = 0;
        return true;
    }

    void markDirty()
    {
        dirty = true;
        cancelArmed = false;
        armedListingId = 0;
    }

    const Listing* at(size_t slot) const
    {
        return slot < rows.size() && rows[slot].id != 0 ? &rows[slot] : nullptr;
    }
};

inline bool armCancel(Page& page, size_t slot)
{
    const auto* listing = page.at(slot);
    page.cancelArmed = listing != nullptr;
    page.armedListingId = listing == nullptr ? 0 : listing->id;
    return page.cancelArmed;
}

inline bool canCancel(const Page& page, size_t slot)
{
    const auto* listing = page.at(slot);
    return listing != nullptr && page.cancelArmed && page.armedListingId == listing->id;
}

inline bool consumeCancel(Page& page, size_t slot, uint32& listingId)
{
    if (!canCancel(page, slot))
    {
        page.cancelArmed = false;
        page.armedListingId = 0;
        listingId = 0;
        return false;
    }
    listingId = page.armedListingId;
    page.cancelArmed = false;
    page.armedListingId = 0;
    return true;
}

inline bool allowListing(bool unlimited, size_t activeListings, uint32 configuredLimit)
{
    return unlimited || activeListings < configuredLimit;
}

inline bool cancellationSucceeded(Page& page, size_t slot, uint32 listingId)
{
    return page.invalidate(slot, listingId);
}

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
