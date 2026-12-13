#include "../../src/map/auction_display.h"

#include <cassert>
#include <cstdio>
#include <memory>
#include <algorithm>
#include <vector>

using namespace auction_display;

static PageResult databasePage(const std::vector<Listing>& ordered, size_t pageIndex)
{
    PageResult result{};
    result.total = ordered.size();
    result.offset = pageIndex * PageSize;
    for (size_t slot = 0; slot < PageSize && result.offset + slot < ordered.size(); ++slot)
        result.rows[slot] = ordered[result.offset + slot];
    return result;
}

static std::vector<Listing> reversedListings(uint32 count)
{
    std::vector<Listing> rows;
    while (count > 0)
        rows.push_back({ count--, 123, 456, 1 });
    return rows;
}

static void checkPages(uint32 total, size_t expectedPages)
{
    auto rows = reversedListings(total);
    std::sort(rows.begin(), rows.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
    Page page;
    page.refresh(databasePage(rows, 0));
    assert(page.ready && page.total == total && page.count == expectedPages);

    for (size_t index = 0; index < std::max<size_t>(1, expectedPages); ++index)
    {
        assert(page.index == index);
        for (size_t slot = 0; slot < NativeSlots; ++slot)
        {
            const size_t id = index * PageSize + slot + 1;
            const auto* listing = page.at(slot);
            if (slot < PageSize && id <= total)
                assert(listing && listing->id == id && listing->item == 123 && listing->price == 456);
            else
                assert(listing == nullptr);
        }
        page.pending = Navigation::Next;
        page.refresh(databasePage(rows, page.index + 1 < expectedPages ? page.index + 1 : 0));
    }
    assert(page.index == 0);
    std::printf("PASS: %u rows, stable identities, expected page count and wrap\n", total);
}

int main()
{
    checkPages(0, 0);
    checkPages(1, 1);
    checkPages(6, 1);
    checkPages(7, 2);
    checkPages(12, 2);
    checkPages(18, 3);
    checkPages(25, 5);

    auto rows = reversedListings(7);
    std::sort(rows.begin(), rows.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
    Page page;
    page.refresh(databasePage(rows, 0));
    page.pending = Navigation::Previous;
    page.refresh(databasePage(rows, 1));
    assert(page.index == 1 && page.at(0)->id == 7);
    page.refresh(databasePage(rows, 1));
    assert(page.index == 1 && page.pending == Navigation::Stay);
    std::puts("PASS: previous wraps and repeated refresh stays on the selected page");

    for (uint8 slot = 0; slot < NativeSlots; ++slot)
    {
        std::unique_ptr<CBasicPacket> packet(parcel(0x0C, slot, 1, page));
        assert(packet->id() == 0x04C && packet->length() == 60 && packet->sequence() == 0);
        assert(packet->ref<uint8>(4) == 0x0C && packet->ref<uint8>(5) == slot && packet->ref<uint8>(6) == 1);
        if (slot == 0)
        {
            assert(packet->ref<uint8>(0x14) == 3 && packet->ref<uint8>(0x16) == 1);
            assert(packet->ref<uint16>(0x28) == 123 && packet->ref<uint8>(0x2A) == 0);
            assert(packet->ref<uint8>(0x2B) == 2 && packet->ref<uint32>(0x2C) == 456);
            assert(packet->ref<uint8>(0x30) == AUCTION_ID);
        }
        else
        {
            for (size_t offset = 7; offset < packet->length(); ++offset)
                assert(packet->ref<uint8>(offset) == 0);
        }
    }
    std::unique_ptr<CBasicPacket> refusal(parcel(0x0C, 0, 0xE5, page, "Seller"));
    assert(refusal->ref<uint8>(6) == 0xE5 && refusal->ref<uint16>(0x28) == 123);
    assert(strcmp((*refusal)[0x18], "Seller") == 0);
    std::puts("PASS: native packet layout, refusal parcel and explicit partial-page clearing");

    assert(page.at(6) == nullptr && page.at(7) == nullptr && page.at(255) == nullptr);
    assert(parcel(0x0D, 7, 1, page) == nullptr && parcel(0x0C, 255, 1, page) == nullptr);
    rows.resize(6);
    page.pending = Navigation::Stay;
    page.refresh(databasePage(rows, 0));
    assert(page.index == 0 && page.count == 1 && page.at(0)->id == 1);
    std::puts("PASS: invalid slots and recovery when the selected page disappears");

    for (unsigned action = 0; action < 256; ++action)
    {
        for (unsigned slot = 0; slot < 256; ++slot)
        {
            const auto wireAction = static_cast<uint8>(action);
            const auto wireSlot = static_cast<uint8>(slot);
            assert(classify(false, wireAction, wireSlot) == Request::Legacy);
            assert(!experimentalMutation(false, false, wireAction));
            assert(!experimentalMutation(false, true, wireAction));
            assert(!experimentalMutation(true, false, wireAction));
            assert(experimentalMutation(true, true, wireAction) ==
                (action == 0x04 || action == 0x0B || action == 0x0C || action == 0x0E));
            Request expected = Request::Refuse;
            if (action == 5)
                expected = Request::Open;
            else if (action == 10)
                expected = Request::Replay;
            else if (action == 13 && slot < NativeSlots)
                expected = Request::Probe;
            else if (action == 12 && slot < NativeSlots)
                expected = Request::Cancel;
            assert(classify(true, wireAction, wireSlot) == expected);
        }
    }
    std::puts("PASS: exhaustive enabled/disabled action and slot routing, including cancel, post and bid");

    const auto parse = [](const char* text) { return parsePageCommand(text, strlen(text) + 1); };
    assert(parse("!ahpage 5") == 5);
    assert(parse("!ahpage  12 ") == 12);
    assert(parse("!ahpage 99999999999") == 9999);
    assert(parse("!ahpage") == 0);
    assert(parse("!ahpage 0") == 0);
    assert(parse("!ahpage -1") == 0);
    assert(parse("!ahpage two") == 0);
    assert(parse("!ahpages 2") == NotPageCommand);
    assert(parse("!ahnext") == NotPageCommand);
    assert(parse("hello") == NotPageCommand);
    assert(parsePageCommand("!ahpage 57", 9) == 5); // never reads past the packet

    auto jumpRows = reversedListings(25);
    Page jump;
    jump.target = 3;
    jump.pending = Navigation::Jump;
    std::sort(jumpRows.begin(), jumpRows.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
    jump.refresh(databasePage(jumpRows, 3)); // works before Sales Status was ever opened
    assert(jump.index == 3 && jump.pending == Navigation::Stay);
    jump.refresh(databasePage(jumpRows, 3));
    assert(jump.index == 3);
    jump.target = 98;
    jump.pending = Navigation::Jump;
    jump.refresh(databasePage(jumpRows, 4));
    assert(jump.index == 4);
    std::puts("PASS: !ahpage parsing, direct jump and clamping to the last page");

    Page duplicateTuples;
    PageResult duplicateRows{};
    duplicateRows.total = 2;
    duplicateRows.rows[0] = { 901, 77, 500, 0 };
    duplicateRows.rows[1] = { 902, 77, 500, 0 };
    duplicateTuples.refresh(duplicateRows);
    assert(duplicateTuples.at(0)->id == 901 && duplicateTuples.at(1)->id == 902);
    assert(armCancel(duplicateTuples, 1) && canCancel(duplicateTuples, 1));
    assert(!canCancel(duplicateTuples, 0));
    assert(cancellationSucceeded(duplicateTuples, 1, 902));
    assert(duplicateTuples.at(0)->id == 901 && duplicateTuples.at(1) == nullptr);
    assert(!cancellationSucceeded(duplicateTuples, 1, 902));
    assert(!armCancel(duplicateTuples, 1));
    assert(armCancel(duplicateTuples, 0));
    duplicateTuples.pending = Navigation::Next;
    duplicateTuples.refresh(duplicateRows);
    assert(!consumeCancel(duplicateTuples, 0, duplicateTuples.armedListingId));
    std::puts("PASS: duplicate tuples, exact identity cancellation, repeated cancel and stable slots");

    Page transitioned;
    auto transitionRows = reversedListings(37);
    std::sort(transitionRows.begin(), transitionRows.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
    transitioned.refresh(databasePage(transitionRows, 0));
    transitioned.pending = Navigation::Next;
    transitioned.refresh(databasePage(transitionRows, 1));
    assert(transitioned.index == 1 && transitioned.at(0)->id == 7);
    assert(armCancel(transitioned, 0));
    transitioned.pending = Navigation::Jump;
    transitioned.target = 6;
    transitioned.refresh(databasePage(transitionRows, 6));
    assert(transitioned.index == 6 && transitioned.at(0)->id == 37);
    assert(!canCancel(transitioned, 0)); // transition clears any armed old-page slot

    transitionRows.resize(6);
    transitioned.pending = Navigation::Stay;
    transitioned.refresh(databasePage(transitionRows, 1));
    assert(transitioned.index == 0 && transitioned.count == 1 && transitioned.at(0) == nullptr);
    std::puts("PASS: cancel context cleared on page transition and vanished pages clamp correctly");

    assert(allowListing(true, 500, 7));
    assert(!allowListing(false, 7, 7));
    assert(allowListing(false, 6, 7));
    assert(!allowListing(false, 500, 0));
    assert(RefreshCooldownMs == 1500);
    assert(5000 > RefreshCooldownMs); // legacy path retains its five-second history interval
    assert(navigationTarget(Navigation::Next, 4, 0, 5) == 0);
    assert(navigationTarget(Navigation::Previous, 0, 0, 5) == 4);
    assert(navigationTarget(Navigation::Jump, 1, 3, 5) == 3);
    assert(navigationTarget(Navigation::Jump, 1, 99, 5) == 4);
    std::puts("PASS: listing-limit policy is independent of page-cache size");

    auto hugeRows = reversedListings(250000);
    std::sort(hugeRows.begin(), hugeRows.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
    Page hugePage;
    hugePage.pending = Navigation::Jump;
    hugePage.target = 41666;
    hugePage.refresh(databasePage(hugeRows, 41666));
    assert(hugePage.total == 250000 && hugePage.count == 41667);
    assert(hugePage.at(0) && hugePage.at(0)->id == 249997);
    std::puts("PASS: large listing collection page metadata");

    assert(parse("!ahpage 2 extra") == 0);
    assert(parse("!ahpage 2\t") == 0);
    assert(parse("!ahpage2") == NotPageCommand);
    std::puts("PASS: malformed navigation commands are rejected");
    return 0;
}
