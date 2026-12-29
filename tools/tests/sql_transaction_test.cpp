#include "../../src/common/sql_transaction.h"

#include <cassert>
#include <cstdio>

int main()
{
    using State = SqlManagedTransactionState;
    using Phase = State::Phase;

    State handle;
    assert(handle.connected(1));
    State::Owner missing;
    assert(!handle.validate(missing));

    State::Owner owner;
    assert(handle.acquire(owner));
    assert(owner.valid() && owner.token != 0);
    assert(!handle.acquire(missing)); // Nested acquire is refused.
    assert(!handle.validate(owner));  // Acquired capability is not active yet.
    assert(handle.begin(owner));
    assert(handle.validate(owner));

    State::Owner wrong = owner;
    ++wrong.token;
    assert(!handle.validate(wrong));
    assert(!handle.release(wrong));
    assert(handle.validate(owner)); // Failed foreign release does not steal ownership.

    assert(handle.release(owner));
    assert(!handle.validate(owner)); // Release invalidates the capability.
    assert(handle.phase() == Phase::Ready);

    State::Owner stale;
    assert(handle.acquire(stale));
    assert(handle.begin(stale));
    handle.quarantine();
    assert(!handle.validate(stale));
    assert(!handle.connected(2)); // Ordinary connect notification cannot heal quarantine.
    assert(!handle.validateAcquired(stale));
    State::Owner none;
    assert(!handle.acquire(none)); // No transition leaves quarantine.

    // A new connection object never honours a capability from a discarded one.
    State replacement;
    assert(replacement.connected(2));
    assert(!replacement.validateAcquired(stale));
    State::Owner fresh;
    assert(replacement.acquire(fresh));
    assert(fresh.valid() && fresh.generation == 2);
    assert(!replacement.validateAcquired(stale));
    assert(replacement.releaseBeforeBegin(fresh));
    assert(!replacement.validateAcquired(fresh));
    std::puts("PASS: capability acquisition, validation, release, quarantine and discard/recreate");
    return 0;
}
