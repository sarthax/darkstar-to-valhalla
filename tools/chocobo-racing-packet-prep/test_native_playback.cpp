#include "../../src/map/chocobo_playback.h"

#include <array>
#include <cassert>
#include <iostream>
#include <limits>

using namespace chocobo_playback;

constexpr std::uint32_t CharacterId = 7;

namespace
{
void TestOneShot()
{
    OneShot shot;
    assert(!shot.consume(false, 1, CharacterId, CharacterId, true, true, -59, -14, -124));
    assert(!shot.consume(true, 0, CharacterId, CharacterId, true, true, -59, -14, -124));
    assert(!shot.consume(true, 1, CharacterId + 1, CharacterId, true, true, -59, -14, -124));
    assert(!shot.consume(true, 1, CharacterId, CharacterId, false, true, -59, -14, -124));
    assert(!shot.consume(true, 1, CharacterId, CharacterId, true, false, -59, -14, -124));
    assert(!shot.consume(true, 1, CharacterId, CharacterId, true, true, -4, -14, -124));
    assert(!shot.consume(true, 1, CharacterId, CharacterId, true, true, -59, -8, -124));
    assert(!shot.consume(true, 1, CharacterId, CharacterId, true, true, -59, -14, -146));
    assert(!shot.consume(true, 1, CharacterId, CharacterId, true, true, -59, -14, std::numeric_limits<float>::quiet_NaN()));
    assert(shot.consume(true, 1, CharacterId, CharacterId, true, true, -59, -14, -124));
    assert(!shot.consume(true, 1, CharacterId, CharacterId, true, true, -59, -14, -124));

    // The one-shot token is independent of the character and its connections.
    Session firstConnection;
    firstConnection.begin(Clock::now());
    firstConnection = {};
    const Session reconnected;
    assert(!firstConnection.active() && !reconnected.active());
    assert(!shot.consume(true, 1, CharacterId, CharacterId, true, true, -59, -14, -124));
}

void TestCallbacks()
{
    const auto now = Clock::now();
    Session session;
    assert(!session.active());
    session.begin(now);
    assert(session.active());
    assert(session.callback(now, EventId, 1, 5) == Reply::Intro);
    assert(session.callback(now, EventId, 1, 274) == Reply::FirstHalf);
    assert(session.callback(now, EventId, 1, 530) == Reply::SecondHalf);
    assert(session.callback(now, EventId, 1, 5) == Reply::Duplicate);
    assert(session.callback(now, EventId, 1, 17) == Reply::PayoutBoundary);
    assert(session.callback(now, EventId, 1, 274) == Reply::Halted);
    assert(session.callback(now, EventId, 0, 0x40000000) == Reply::Finish);
    session = {};
    assert(!session.active());

    session.begin(now);
    assert(session.callback(now, EventId, 1, 510) == Reply::Unsupported);
    assert(session.callback(now, EventId, 1, 5) == Reply::Halted);
    session = {};
    session.begin(now);
    assert(session.callback(now, EventId + 1, 0, 0) == Reply::Unsupported);
    session = {};
    session.begin(now);
    assert(session.callback(now, EventId, 2, 5) == Reply::Unsupported);
    session = {};
    session.begin(now);
    session.halt();
    assert(session.callback(now, EventId, 1, 5) == Reply::Halted);
    session = {};
    session.begin(now);
    assert(session.callback(now + PlaybackLimit, EventId, 1, 5) == Reply::Expired);
}

void TestFixture()
{
    assert(EventId == 210 && StartFlags == 9 && DisplayId == 0x3c0004 && Filler == 10);
    assert(Showing == 0xfffffffb && Counter == 0);
    constexpr std::uint8_t frames[6][200] = {
#include "../../src/map/chocobo_playback_fixture.inc"
    };
    constexpr std::array<int, 6> modes = {1, 2, 3, 3, 4, 5};
    constexpr std::array<int, 6> indexes = {0, 0, 0, 16, 0, 0};
    constexpr std::array<int, 6> sizes = {8, 96, 192, 192, 4, 0};
    for (std::size_t index = 0; index < modes.size(); ++index)
    {
        const auto& frame = frames[index];
        assert(frame[0] == 0x69 && frame[1] == 0x64 && frame[2] == 0 && frame[3] == 0);
        assert(frame[4] == modes[index] && frame[5] == indexes[index] && frame[6] == sizes[index]);
    }
    assert(frames[4][8] == 0x17 && frames[4][9] == 0x30 && frames[4][10] == 0x45 && frames[4][11] == 0x26);
}
}

int main()
{
    TestOneShot();
    TestCallbacks();
    TestFixture();
    std::cout << "PASS: one-shot restrictions, event callback boundaries and native fixture\n";
}
