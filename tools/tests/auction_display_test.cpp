#include "../../src/map/auction_display.h"

#include <cassert>
#include <cstdio>
#include <memory>

using namespace auction_display;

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
    Page page;
    page.refresh(rows);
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
        page.refresh(rows);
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
    Page page;
    page.refresh(rows);
    page.pending = Navigation::Previous;
    page.refresh(rows);
    assert(page.index == 1 && page.at(0)->id == 7);
    page.refresh(rows);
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
    rows.pop_back();
    page.refresh(rows);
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
    jump.refresh(jumpRows); // works before Sales Status was ever opened
    assert(jump.index == 3 && jump.pending == Navigation::Stay);
    jump.refresh(jumpRows);
    assert(jump.index == 3);
    jump.target = 98;
    jump.pending = Navigation::Jump;
    jump.refresh(jumpRows);
    assert(jump.index == 4);
    std::puts("PASS: !ahpage parsing, direct jump and clamping to the last page");
    return 0;
}
