// AH-SELL-1 offline test of src/map/ah_listing_rules.h. Build: cl /EHsc /std:c++17 /Isrc\map this_file
#include "ah_listing_rules.h"
#include <cstdio>

using namespace ah_listing;

static int fails = 0, total = 0;
static void expect(const char* name, Refusal got, Refusal want)
{
    ++total;
    if (got != want) { ++fails; printf("FAIL %s got=%d want=%d\n", name, (int)got, (int)want); }
}

int main()
{
    Facts ok;
    ok.present = true; ok.slot = 3; ok.itemId = 4096; ok.quantity = 12; ok.stackSize = 12;
    expect("single", check(ok, 100, false), Refusal::None);
    expect("stack", check(ok, 100, true), Refusal::None);
    expect("max_price", check(ok, MaxPrice, false), Refusal::None);
    expect("zero_price", check(ok, 0, false), Refusal::Price);
    expect("over_price", check(ok, MaxPrice + 1, false), Refusal::Price);
    Facts f = ok; f.present = false; expect("empty_slot", check(f, 100, false), Refusal::NoItem);
    f = ok; f.slot = 0; expect("slot_zero", check(f, 100, false), Refusal::Currency);
    f = ok; f.currency = true; expect("currency", check(f, 100, false), Refusal::Currency);
    f = ok; f.itemId = 0xFFFF; expect("gil_id", check(f, 100, false), Refusal::Currency);
    f = ok; f.locked = true; expect("locked", check(f, 100, false), Refusal::Locked);
    f = ok; f.noAuction = true; expect("no_auction", check(f, 100, false), Refusal::NotAuctionable);
    f = ok; f.reserved = 1; expect("in_trade", check(f, 100, false), Refusal::Reserved);
    f = ok; f.asked = true; f.askedItemId = 4097; expect("item_changed", check(f, 100, false), Refusal::ItemChanged);
    f = ok; f.asked = true; f.askedItemId = 4096; expect("item_same", check(f, 100, false), Refusal::None);
    f = ok; f.quantity = 11; expect("partial_stack", check(f, 100, true), Refusal::Quantity);
    f = ok; f.stackSize = 1; f.quantity = 1; expect("stack_of_unstackable", check(f, 100, true), Refusal::Quantity);
    f = ok; f.quantity = 0; expect("nothing_held", check(f, 100, false), Refusal::Quantity);
    printf("ah_listing_rules_test: %d checks, %d failures\n", total, fails);
    return fails ? 1 : 0;
}
