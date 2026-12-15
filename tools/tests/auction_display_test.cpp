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
    checkPages(7, 1);
    checkPages(8, 2);
    checkPages(14, 2);
    checkPages(21, 3);
    checkPages(25, 4);

    auto rows = reversedListings(8);
    std::sort(rows.begin(), rows.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
    Page page;
    page.refresh(databasePage(rows, 0));
    page.pending = Navigation::Previous;
    page.refresh(databasePage(rows, 1));
    assert(page.index == 1 && page.at(0)->id == 8);
    page.refresh(databasePage(rows, 1));
    assert(page.index == 1 && page.pending == Navigation::Stay);
    std::puts("PASS: previous wraps and repeated refresh stays on the selected page");

    for (uint8 slot = 0; slot < NativeSlots; ++slot)
    {
        page.rows = {};
        page.rows[slot] = { static_cast<uint32>(slot + 1), 123, 456, 1 };
        std::unique_ptr<CBasicPacket> packet(parcel(0x0C, slot, 1, page));
        assert(packet->id() == 0x04C && packet->length() == 60 && packet->sequence() == 0);
        assert(packet->ref<uint8>(4) == 0x0C && packet->ref<uint8>(5) == slot && packet->ref<uint8>(6) == 1);
        if (slot < PageSize)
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
    page.rows = {};
    for (size_t slot = 0; slot < PageSize; ++slot)
        page.rows[slot] = { static_cast<uint32>(7 + slot), 123, 456, 1 };
    assert(armCancel(page, 6) && canCancel(page, 6));
    for (size_t slot = 0; slot < PageSize; ++slot)
        assert(armCancel(page, slot));
    for (size_t slot = 0; slot < PageSize; ++slot)
        assert(canCancel(page, slot));
    uint32 independentlyArmedId = 0;
    assert(consumeCancel(page, 3, independentlyArmedId) && independentlyArmedId == 10);
    assert(!canCancel(page, 3));
    for (size_t slot = 0; slot < PageSize; ++slot)
        if (slot != 3)
            assert(canCancel(page, slot));
    std::puts("PASS: all seven probes arm independently; consuming one slot preserves others");
    const size_t probeOrders[][PageSize] = {
        { 6, 5, 4, 3, 2, 1, 0 },
        { 2, 5, 0, 6, 1, 4, 3 }
    };
    for (const auto& order : probeOrders)
    {
        page.armedListingIds = {};
        for (const size_t slot : order)
            assert(armCancel(page, slot));
        for (size_t slot = 0; slot < PageSize; ++slot)
            assert(canCancel(page, slot));
    }
    std::puts("PASS: reverse and mixed probe batches retain per-slot eligibility");
    uint32 seventhListingId = 0;
    assert(consumeCancel(page, 6, seventhListingId) && seventhListingId == 13);
    assert(cancellationSucceeded(page, 6, 13));
    assert(page.at(6) == nullptr && page.at(0)->id == 7);
    std::puts("PASS: seventh native slot parcel, arm, consume and cancellation tombstone");
    std::unique_ptr<CBasicPacket> refusal(parcel(0x0C, 0, 0xE5, page, "Seller"));
    assert(refusal->ref<uint8>(6) == 0xE5 && refusal->ref<uint16>(0x28) == 123);
    assert(strcmp((*refusal)[0x18], "Seller") == 0);
    Page afterCancel = page;
    assert(cancellationSucceeded(afterCancel, 0, 7));
    std::unique_ptr<CBasicPacket> canceled(parcel(0x0C, 0, 0, afterCancel));
    assert(canceled->ref<uint8>(4) == 0x0C && canceled->ref<uint8>(5) == 0);
    assert(canceled->ref<uint8>(6) == 0);
    for (size_t offset = 7; offset < canceled->length(); ++offset)
        assert(canceled->ref<uint8>(offset) == 0);
    std::puts("PASS: byte-level success result 0, refusal parcel and explicit partial-page clearing");

    assert(page.at(7) == nullptr && page.at(255) == nullptr);
    assert(parcel(0x0D, 7, 1, page) == nullptr && parcel(0x0C, 255, 1, page) == nullptr);
    assert(parcel(0x0C, NativeSlots, 0xE5, page) == nullptr);
    rows.resize(4);
    Page partialPage;
    std::vector<Listing> partialRows(rows.begin(), rows.begin() + 4);
    auto partialResult = databasePage(partialRows, 0);
    partialResult.total = partialRows.size();
    for (size_t slot = 0; slot < partialResult.rows.size(); ++slot)
        if (slot >= partialResult.total)
            partialResult.rows[slot] = {};
    partialPage.refresh(partialResult);
    assert(partialPage.index == 0 && partialPage.count == 1 && partialPage.at(0)->id == 1);
    for (size_t slot = partialRows.size(); slot < PageSize; ++slot)
        assert(partialPage.at(slot) == nullptr);
    assert(!armCancel(partialPage, 6));
    assert(!canCancel(partialPage, 6));
    assert(armCancel(partialPage, 0) && canCancel(partialPage, 0));
    assert(!armCancel(partialPage, PageSize));
    assert(canCancel(partialPage, 0));
    std::puts("PASS: unused slots cleared on partial pages");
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
            const bool expectedMutation = action == 0x04 || action == 0x0B ||
                (action == 0x0C && slot < NativeSlots) || action == 0x0E;
            assert(experimentalMutation(true, true, wireAction, wireSlot) == expectedMutation);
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
    assert(classify(true, 0x0C, NativeSlots) == Request::Refuse);
    assert(!experimentalMutation(true, true, 0x0C, NativeSlots));
    assert(parcel(0x0C, NativeSlots, 0xE5, page) == nullptr); // invalid slot never enqueued
    assert(classify(true, 0x0A, 0) == Request::Replay);
    assert(classify(true, 0x05, 0) == Request::Open);
    assert(classify(true, 0x04, 0) == Request::Refuse);
    assert(experimentalMutation(true, true, 0x04)); // Sell follows its native writable handler
    Page replay;
    assert(!replayCacheUsable(replay)); // uninitialized replay cannot open Sales Status
    replay.refresh(databasePage(reversedListings(8), 0));
    assert(replayCacheUsable(replay));
    replay.markDirty();
    assert(!replayCacheUsable(replay)); // dirty replay cannot implicitly refresh/open
    replay.dirty = false;
    replay.pending = Navigation::Next;
    assert(!replayCacheUsable(replay)); // stale navigation context is not replayable
    replay.pending = Navigation::Stay;
    assert(replayCacheUsable(replay));
    std::puts("PASS: combined enabled/disabled action-slot routing and invalid cancel guard");
    std::puts("PASS: explicit Sales Status open, non-opening replay cache guards, and native Sell routing");

    const auto parse = [](const char* text) { return parsePageCommand(text, strlen(text) + 1); };
    assert(parse("!ahpage 5") == 5);
    assert(parse("!ahpage  12 ") == 12);
    assert(parse("!ahpage 12345") == 12345);
    assert(parse("!ahpage 999999999999999999999999") == std::numeric_limits<int>::max());
    assert(parse("!ahpage") == 0);
    assert(parse("!ahpage 0") == 0);
    assert(parse("!ahpage -1") == 0);
    assert(parse("!ahpage two") == 0);
    assert(parse("!ahpages 2") == NotPageCommand);
    assert(parse("!ahnext") == NotPageCommand);
    assert(parse("hello") == NotPageCommand);
    assert(parsePageCommand("!ahpage 57", 9) == 5); // never reads past the packet
    assert(parse("!ahpage\t12") == 12);
    assert(parseNavigationCommand("!ahnext", 7) == NavigationCommand::Next);
    assert(parseNavigationCommand("!ahprev \t", 9) == NavigationCommand::Previous);
    assert(parseNavigationCommand("!ahnext 1", 9) == NavigationCommand::None);
    assert(parseNavigationCommand("!ahnextish", 10) == NavigationCommand::None);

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
    jump.refresh(databasePage(jumpRows, 3));
    assert(jump.index == 3);
    std::puts("PASS: !ahpage parsing and direct jump");
    auto clampRows = reversedListings(25);
    std::sort(clampRows.begin(), clampRows.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
    Page clamped;
    clamped.target = 98;
    clamped.pending = Navigation::Jump;
    clamped.refresh(databasePage(clampRows, 3));
    assert(clamped.index == 3 && clamped.count == 4);
    std::puts("PASS: !ahpage jump clamps to last page with seven-listing boundaries");

    Page duplicateTuples;
    PageResult duplicateRows{};
    duplicateRows.total = 7;
    for (size_t slot = 0; slot < PageSize; ++slot)
        duplicateRows.rows[slot] = { static_cast<uint32>(901 + slot), 77, 500, 0 };
    duplicateTuples.refresh(duplicateRows);
    assert(duplicateTuples.at(0)->id == 901 && duplicateTuples.at(6)->id == 907);
    for (int slot = static_cast<int>(PageSize) - 1; slot >= 0; --slot)
    {
        const auto listingId = static_cast<uint32>(901 + slot);
        assert(armCancel(duplicateTuples, slot) && canCancel(duplicateTuples, slot));
        uint32 consumedListingId = 0;
        assert(consumeCancel(duplicateTuples, slot, consumedListingId));
        assert(consumedListingId == listingId);
        assert(cancellationSucceeded(duplicateTuples, slot, listingId));
        assert(duplicateTuples.at(slot) == nullptr);
        for (size_t other = 0; other < PageSize; ++other)
            if (other != static_cast<size_t>(slot))
                assert(duplicateTuples.at(other) == nullptr || duplicateTuples.at(other)->id == 901 + other);
    }
    assert(duplicateTuples.total == 0 && duplicateTuples.count == 0);
    duplicateRows.total = 7;
    for (size_t slot = 0; slot < PageSize; ++slot)
        duplicateRows.rows[slot] = { static_cast<uint32>(903 + slot), 77, 500, 0 };
    duplicateTuples.refresh(duplicateRows);
    assert(armCancel(duplicateTuples, 0));
    duplicateTuples.markDirty();
    assert(!armCancel(duplicateTuples, 1) && !canCancel(duplicateTuples, 0));
    duplicateTuples.refresh(duplicateRows);
    duplicateTuples.pending = Navigation::Next;
    assert(!armCancel(duplicateTuples, 0));
    duplicateTuples.pending = Navigation::Stay;
    assert(armCancel(duplicateTuples, 0));
    assert(cancellationSucceeded(duplicateTuples, 0, 903));
    assert(duplicateTuples.at(0) == nullptr && duplicateTuples.at(1)->id == 904);
    for (size_t slot = 1; slot < PageSize; ++slot)
    {
        const auto listingId = static_cast<uint32>(903 + slot);
        assert(armCancel(duplicateTuples, slot));
        assert(cancellationSucceeded(duplicateTuples, slot, listingId));
    }
    assert(duplicateTuples.total == 0 && duplicateTuples.count == 0);
    std::puts("PASS: duplicate tuples, dirty-cache rearming and sequential cancellation");

    Page failedThenValid;
    auto failedRows = databasePage(reversedListings(7), 0);
    for (size_t slot = 0; slot < PageSize; ++slot)
        failedRows.rows[slot] = { static_cast<uint32>(1001 + slot), 77, 500, 0 };
    failedThenValid.refresh(failedRows);
    for (size_t slot = 0; slot < PageSize; ++slot)
        assert(armCancel(failedThenValid, slot));
    uint32 failedListingId = 0;
    assert(consumeCancel(failedThenValid, 2, failedListingId) && failedListingId == 1003);
    // Model a DB/transaction refusal after eligibility has been consumed.
    assert(!canCancel(failedThenValid, 2));
    assert(canCancel(failedThenValid, 5));
    uint32 validListingId = 0;
    assert(consumeCancel(failedThenValid, 5, validListingId) && validListingId == 1006);
    assert(cancellationSucceeded(failedThenValid, 5, validListingId));
    assert(failedThenValid.at(2)->id == 1003 && failedThenValid.at(5) == nullptr);
    std::puts("PASS: failed selected cancellation does not disarm another eligible slot");

    Page transitioned;
    auto transitionRows = reversedListings(50);
    std::sort(transitionRows.begin(), transitionRows.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
    transitioned.refresh(databasePage(transitionRows, 0));
    transitioned.pending = Navigation::Next;
    transitioned.refresh(databasePage(transitionRows, 1));
    assert(transitioned.index == 1 && transitioned.at(0)->id == 8);
    assert(armCancel(transitioned, 0));
    assert(transitioned.invalidate(0, 8));
    assert(transitioned.at(0) == nullptr && transitioned.at(1)->id == 9);
    transitioned.refresh(databasePage(transitionRows, 1));
    assert(transitioned.index == 1 && transitioned.at(0)->id == 8);
    assert(armCancel(transitioned, 6) && transitioned.at(6)->id == 14);
    transitioned.pending = Navigation::Jump;
    transitioned.target = 7;
    transitioned.refresh(databasePage(transitionRows, 7));
    assert(transitioned.index == 7 && transitioned.at(0)->id == 50);
    assert(!canCancel(transitioned, 0)); // transition clears any armed old-page slot

    transitionRows.resize(PageSize);
    transitioned.pending = Navigation::Stay;
    assert(transitioned.refresh(databasePage(transitionRows, 0)));
    assert(transitioned.index == 0 && transitioned.count == 1 && transitioned.at(0)->id == 1);
    Page inconsistent;
    PageResult badPage{};
    badPage.total = 12;
    badPage.offset = PageSize;
    assert(!inconsistent.refresh(badPage) && !inconsistent.ready);
    std::puts("PASS: cancel context cleared on page transition and vanished pages clamp correctly");

    assert(allowListing(true, 500, 7));
    assert(!allowListing(false, 7, 7));
    assert(allowListing(false, 6, 7));
    assert(allowListing(false, 500, 0));
    assert(listingAllowed(true, false, 500, 7)); // writable pagination is unlimited by owner policy
    assert(!listingAllowed(false, false, 7, 7)); // default-off legacy seven-listing cap
    assert(listingAllowed(false, false, 500, 0)); // zero configured limit means unlimited
    assert(listingAllowed(false, true, 500, 7));
    assert(RefreshCooldownMs == 1500);
    assert(LegacyRefreshCooldownMs == 5000);
    assert(!refreshCooldownElapsed(true, 1499) && refreshCooldownElapsed(true, 1500));
    assert(!refreshCooldownElapsed(false, 5000) && refreshCooldownElapsed(false, 5001));
    Page cooldown;
    assert(cooldown.refreshAllowed(100));
    cooldown.recordRefreshAttempt(100);
    assert(!cooldown.refreshAllowed(1599) && cooldown.refreshAllowed(1600));
    assert(navigationTarget(Navigation::Next, 4, 0, 5) == 0);
    assert(navigationTarget(Navigation::Previous, 0, 0, 5) == 4);
    assert(navigationTarget(Navigation::Jump, 1, 3, 5) == 3);
    assert(navigationTarget(Navigation::Jump, 1, 99, 5) == 4);
    std::puts("PASS: writable-unlimited policy, legacy cap and separate cooldowns");

    auto hugeRows = reversedListings(250000);
    std::sort(hugeRows.begin(), hugeRows.end(), [](const Listing& a, const Listing& b) { return a.id < b.id; });
    Page hugePage;
    hugePage.pending = Navigation::Jump;
    hugePage.target = 35714;
    hugePage.refresh(databasePage(hugeRows, 35714));
    assert(hugePage.total == 250000 && hugePage.count == 35715);
    assert(hugePage.at(0) && hugePage.at(0)->id == 249999);
    std::puts("PASS: large listing collection page metadata");

    assert(parse("!ahpage 2 extra") == 0);
    assert(parse("!ahpage 2\t") == 2);
    assert(parse("!ahpage 2\tbad") == 0);
    assert(parse("!ahpage2") == NotPageCommand);
    std::puts("PASS: malformed navigation commands are rejected");
    return 0;
}
