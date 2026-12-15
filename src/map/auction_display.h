#ifndef DSP_AUCTION_DISPLAY_H
#define DSP_AUCTION_DISPLAY_H

#include <algorithm>
#include <array>
#include <limits>
#include <string>

#include "packets/auction_house.h"

namespace auction_display
{
constexpr size_t NativeSlots = 7;
constexpr size_t PageSize = NativeSlots;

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

inline bool experimentalMutation(bool pages, bool writable, uint8 action, uint8 slot = 0)
{
    if (action == 0x0C && slot >= NativeSlots)
        return false;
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
constexpr uint32 LegacyRefreshCooldownMs = 5000;

inline bool refreshCooldownElapsed(bool pagination, uint32 elapsed)
{
    return pagination ? elapsed >= RefreshCooldownMs : elapsed > LegacyRefreshCooldownMs;
}

// "!ahpage N": returns N (1-based, saturating only at int max), 0 if N is
// missing or invalid, or NotPageCommand if the text is some other chat line.
inline int parsePageCommand(const char* text, size_t length)
{
    if (text == nullptr)
        return 0;
    const char* end = std::find(text, text + length, '\0');
    const std::string line(text, end);
    if (line.compare(0, 7, "!ahpage") != 0)
        return NotPageCommand;
    if (line.size() > 7 && line[7] != ' ' && line[7] != '\t')
        return NotPageCommand;

    const size_t first = line.find_first_not_of(" \t", 7);
    if (first == std::string::npos)
        return 0;
    const size_t last = line.find_last_not_of(" \t");
    const std::string number = line.substr(first, last - first + 1);
    if (number.find_first_not_of("0123456789") != std::string::npos)
        return 0;

    int page = 0;
    for (const char digit : number)
    {
        const int value = digit - '0';
        page = page > (std::numeric_limits<int>::max() - value) / 10 ?
            std::numeric_limits<int>::max() : page * 10 + value;
    }
    return page;
}

enum class NavigationCommand { None, Next, Previous };

inline NavigationCommand parseNavigationCommand(const char* text, size_t length)
{
    if (text == nullptr)
        return NavigationCommand::None;
    const char* end = std::find(text, text + length, '\0');
    std::string line(text, end);
    while (!line.empty() && (line.back() == ' ' || line.back() == '\t'))
        line.pop_back();
    if (line == "!ahnext")
        return NavigationCommand::Next;
    if (line == "!ahprev")
        return NavigationCommand::Previous;
    return NavigationCommand::None;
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
    std::array<uint32, PageSize> armedListingIds{};
    uint32 refreshTimestamp = 0;
    bool refreshAttempted = false;
    std::array<Listing, PageSize> rows{};

    bool refreshAllowed(uint32 now) const
    {
        return !refreshAttempted ||
            refreshCooldownElapsed(true, now - refreshTimestamp);
    }

    void recordRefreshAttempt(uint32 now)
    {
        refreshTimestamp = now;
        refreshAttempted = true;
    }

    bool cacheValid() const
    {
        return ready && !dirty;
    }

    bool refresh(const PageResult& result)
    {
        const size_t oldIndex = index;
        const Navigation action = pending;
        const size_t nextCount = result.total / PageSize + (result.total % PageSize != 0);
        const size_t nextIndex = navigationTarget(action, ready ? oldIndex : 0, target, nextCount);

        const size_t start = nextIndex * PageSize;
        if (result.offset != start)
            return false;

        total = result.total;
        count = nextCount;
        index = nextIndex;
        pageChanged = ready && oldIndex != index;
        rows = result.rows;
        for (size_t slot = 0; slot < PageSize; ++slot)
        {
            if (start + slot >= total)
                rows[slot] = {};
        }
        pending = Navigation::Stay;
        ready = true;
        dirty = false;
        armedListingIds = {};
        return true;
    }

    bool invalidate(size_t slot, uint32 listingId)
    {
        if (slot >= PageSize || rows[slot].id == 0 || rows[slot].id != listingId)
            return false;
        rows[slot] = {};
        armedListingIds[slot] = 0;
        return true;
    }

    void markDirty()
    {
        dirty = true;
        armedListingIds = {};
    }

    const Listing* at(size_t slot) const
    {
        return slot < rows.size() && rows[slot].id != 0 ? &rows[slot] : nullptr;
    }
};

inline bool replayCacheUsable(const Page& page)
{
    return page.cacheValid() && page.pending == Navigation::Stay;
}

inline bool armCancel(Page& page, size_t slot)
{
    const auto* listing = page.at(slot);
    if (slot >= PageSize)
        return false;
    page.armedListingIds[slot] = page.cacheValid() && page.pending == Navigation::Stay && listing != nullptr ?
        listing->id : 0;
    return page.armedListingIds[slot] != 0;
}

inline bool canCancel(const Page& page, size_t slot)
{
    const auto* listing = page.at(slot);
    return page.cacheValid() && page.pending == Navigation::Stay && listing != nullptr &&
        slot < PageSize && page.armedListingIds[slot] != 0 && page.armedListingIds[slot] == listing->id;
}

inline bool consumeCancel(Page& page, size_t slot, uint32& listingId)
{
    if (!canCancel(page, slot))
    {
        if (slot < PageSize)
            page.armedListingIds[slot] = 0;
        listingId = 0;
        return false;
    }
    listingId = page.armedListingIds[slot];
    page.armedListingIds[slot] = 0;
    return true;
}

inline bool allowListing(bool unlimited, size_t activeListings, uint32 configuredLimit)
{
    return unlimited || configuredLimit == 0 || activeListings < configuredLimit;
}

inline bool listingAllowed(bool writablePagination, bool unlimited,
    size_t activeListings, uint32 configuredLimit)
{
    return allowListing(writablePagination || unlimited, activeListings, configuredLimit);
}

inline bool cancellationSucceeded(Page& page, size_t slot, uint32 listingId)
{
    if (!page.invalidate(slot, listingId))
        return false;
    if (page.total != 0)
        --page.total;
    page.count = page.total / PageSize + (page.total % PageSize != 0);
    if (page.count == 0)
        page.index = 0;
    return true;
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
