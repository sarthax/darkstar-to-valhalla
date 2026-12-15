// Offline decision table for the production adapter's precheck (no server types, no database).
#include "../../../src/map/utils/ah_cancel_inventory_adapter.h"
#include <cstdio>

using namespace ah_cancel;
static int g_checks = 0, g_fail = 0;
#define CHECK(c) do { ++g_checks; if (!(c)) { ++g_fail; printf("FAIL line %d: %s\n", __LINE__, #c); } } while (0)

static ItemFacts ok() { ItemFacts f; f.templateFound = true; f.stackSize = 12; f.freeSlots = 3; return f; }

int main()
{
    CHECK(evaluate(ok(), 0, 1, true) == PrecheckCode::Ok);
    CHECK(evaluate(ok(), 1, 12, true) == PrecheckCode::Ok);
    CHECK(evaluate(ok(), 0, 1, false) == PrecheckCode::NoAuthority);               // wrong thread / wrong character / unbound
    { ItemFacts f = ok(); f.templateFound = false; CHECK(evaluate(f, 0, 1, true) == PrecheckCode::ItemInvalid); }
    { ItemFacts f = ok(); f.isCurrency = true; CHECK(evaluate(f, 0, 1, true) == PrecheckCode::ItemInvalid); }
    CHECK(evaluate(ok(), 0, 0, true) == PrecheckCode::QuantityInvalid);
    CHECK(evaluate(ok(), 0, 2, true) == PrecheckCode::QuantityInvalid);            // a single must be quantity 1
    CHECK(evaluate(ok(), 1, 13, true) == PrecheckCode::QuantityInvalid);          // larger than the template stack: never split silently
    { ItemFacts f = ok(); f.stackSize = 1; CHECK(evaluate(f, 1, 1, true) == PrecheckCode::QuantityInvalid); } // "stack" of an unstackable item
    { ItemFacts f = ok(); f.freeSlots = 0; CHECK(evaluate(f, 0, 1, true) == PrecheckCode::NoFreeSlot); }
    { ItemFacts f = ok(); f.isRare = true; f.alreadyOwned = true; CHECK(evaluate(f, 0, 1, true) == PrecheckCode::RareConflict); }
    { ItemFacts f = ok(); f.isRare = true; f.alreadyOwned = false; CHECK(evaluate(f, 0, 1, true) == PrecheckCode::Ok); }
    { ItemFacts f = ok(); f.freeSlots = 0; f.alreadyOwned = true; CHECK(evaluate(f, 0, 1, true) == PrecheckCode::NoFreeSlot); } // order is deterministic
    printf("ah_cancel_inventory_adapter_test: %d checks, %d failures\n", g_checks, g_fail);
    return g_fail ? 1 : 0;
}
