#include "../common/showmsg.h"

#include "chocobo_playback.h"
#include "entities/charentity.h"
#include "packets/event.h"
#include "packets/event_update.h"
#include "packets/event_update_string.h"
#include "packets/release.h"
#include "zone.h"

#include <cstdlib>
#include <cstring>
#include <memory>

namespace chocobo_playback
{
namespace
{
constexpr std::uint8_t Frames[6][200] = {
#include "chocobo_playback_fixture.inc"
};
static_assert(sizeof(Frames[0]) <= PACKET_SIZE, "The fixture must fit the DSP packet buffer");
constexpr auto Result = std::uint32_t(Frames[4][8]) | (std::uint32_t(Frames[4][9]) << 8) |
                        (std::uint32_t(Frames[4][10]) << 16) | (std::uint32_t(Frames[4][11]) << 24);
// The first two finishers are in zero-based lanes 2 and 1 for this fixture.
constexpr auto TopLane = 2;

constexpr std::uint8_t StringPacketSize = 0x34; // 0x68 bytes: eight parameters and four 16-byte names; length not retail-verified

// The legacy packet size (0x58 bytes) cuts off the fourth name.
class WideNamesPacket : public CEventUpdateStringPacket
{
public:
    WideNamesPacket(std::string a, std::string b, std::string c, std::string d)
        : CEventUpdateStringPacket(a, b, c, d)
    {
        size = StringPacketSize;
    }
};

void SendRaceNames(CCharEntity& character, const RaceData& race, bool secondHalf)
{
    const auto name = [&](std::size_t lane) { std::string s = race.names[lane]; s.resize(16, '\0'); return s; };
    const std::size_t first = secondHalf ? 4 : 0;
    auto packet = new WideNamesPacket(name(first), name(first + 1), name(first + 2), name(first + 3));
    character.pushPacket(packet);
}

void SendNames(CCharEntity& character, bool secondHalf)
{
    // Legacy CEventUpdateStringPacket copies 15 bytes from each string.
    const auto name = [](char lane) { return std::string("Demo bird ") + lane + std::string(4, '\0'); };
    const char first = secondHalf ? '5' : '1';
    auto packet = new WideNamesPacket(name(first), name(first + 1), name(first + 2), name(first + 3));
    character.pushPacket(packet);
}
}

void HandleCommand(CCharEntity& character, bool hasArguments)
{
    // Command dispatch and the map packet queue run on the map thread.
    static OneShot oneShot;
    const char* setting = std::getenv("DSP_CHOC_PLAYBACK_ONCE");
    const bool enabled = setting && std::strcmp(setting, "1") == 0;
    const auto& position = character.loc.p;
    const bool idle = character.status == STATUS_NORMAL && character.animation == ANIMATION_NONE &&
                      character.m_event.EventID == -1 && !character.m_event.playback.active();

    // The single test character is named by the operator: there is no default.
    const char* allowed = std::getenv("DSP_CHOC_PLAYBACK_CHAR");
    const auto allowedId = static_cast<std::uint32_t>(allowed ? std::strtoul(allowed, nullptr, 10) : 0);
    if (hasArguments || !oneShot.consume(enabled, character.m_GMlevel, character.id, allowedId,
                                         character.getZone() == ZONE_CHOCOBO_CIRCUIT, idle,
                                         position.x, position.y, position.z))
    {
        ShowInfo("[ChocoboPlayback] refused char=%u enabled=%u gm=%u zone=%u idle=%u args=%u\n",
                 character.id, unsigned(enabled), unsigned(character.m_GMlevel),
                 unsigned(character.getZone()), unsigned(idle), unsigned(hasArguments));
        return;
    }

    character.m_event.reset();
    auto start = std::make_unique<CEventPacket>(&character, EventId, 8, DisplayId, DisplayId, Filler);
    // The standard DSP constructor uses the character's current target index and mode 8.
    // Follow the pinned LSB no-NPC EventNum constructor for this one event.
    start->ref<uint16>(0x28) = character.targid;
    start->ref<uint16>(0x2E) = StartFlags;
    character.m_event.playback.begin(Clock::now());
    character.pushPacket(std::move(start));

    for (const auto& frame : Frames)
    {
        auto packet = std::make_unique<CBasicPacket>();
        std::memcpy(static_cast<uint8*>(*packet), frame, sizeof(frame));
        character.pushPacket(std::move(packet));
    }

    ShowInfo("[ChocoboPlayback] queued event=%u flags=%u display=%u and six frames char=%u\n",
             unsigned(EventId), unsigned(StartFlags), DisplayId, character.id);
}

bool StartRace(CCharEntity& character, std::shared_ptr<const RaceData> race)
{
    const auto& position = character.loc.p;
    const bool idle = character.status == STATUS_NORMAL && character.animation == ANIMATION_NONE &&
                      character.m_event.EventID == -1 && !character.m_event.playback.active();
    // Pinned LSB broadcast.lua grandstand filter.
    const bool grandstand = position.x >= -125 && position.x <= -5 && position.y >= -20 && position.y <= -9 &&
                            position.z >= -145 && position.z <= -98;
    if (!race || !idle || !grandstand || character.getZone() != ZONE_CHOCOBO_CIRCUIT)
    {
        return false;
    }

    character.m_event.reset();
    auto start = std::make_unique<CEventPacket>(&character, EventId, 8, race->displayId, race->displayId, Filler);
    start->ref<uint16>(0x28) = character.targid;
    start->ref<uint16>(0x2E) = StartFlags;
    character.m_event.playback.begin(Clock::now(), race);
    character.pushPacket(std::move(start));
    for (const auto& frame : race->frames)
    {
        auto packet = std::make_unique<CBasicPacket>();
        std::memcpy(static_cast<uint8*>(*packet), frame.data(), frame.size());
        character.pushPacket(std::move(packet));
    }
    ShowInfo("[ChocoboPlayback] race session display=%u char=%u\n", race->displayId, character.id);
    return true;
}

bool HandleEventCallback(CCharEntity& character, std::uint16_t eventId, std::uint16_t mode,
                         std::uint32_t option)
{
    auto& session = character.m_event.playback;
    if (!session.active())
    {
        return false;
    }

    ShowInfo("[ChocoboPlayback] RX 05b char=%u event=%u mode=%u rawOption=%u\n",
             character.id, unsigned(eventId), unsigned(mode), option);
    switch (session.callback(Clock::now(), eventId, mode, option))
    {
        case Reply::Finish:
            ShowInfo("[ChocoboPlayback] client End observed; queued standard 052 mode 1\n");
            character.pushPacket(new CReleasePacket(&character, RELEASE_EVENT));
            character.m_event.reset();
            return true;
        case Reply::Intro:
            if (const auto* race = session.race())
            {
                character.pushPacket(new CEventUpdatePacket(race->counter, 0, Filler, 0, race->result, 0, 0, Showing));
                break;
            }
            character.pushPacket(new CEventUpdatePacket(Counter, 0, Filler, 0, Result, 0, 0, Showing));
            break;
        case Reply::Payout:
            if (const auto* race = session.race())
            {
                character.pushPacket(new CEventUpdatePacket(0, 0, race->payout, 0, race->result, 0, 0, Showing));
            }
            break;
        case Reply::FirstHalf:
        case Reply::SecondHalf:
        {
            const bool secondHalf = option == 530;
            if (const auto* race = session.race())
            {
                SendRaceNames(character, *race, secondHalf);
                character.pushPacket(new CEventUpdatePacket(race->intro[secondHalf ? 1 : 0], 0, race->topLane, 0,
                                                            race->result, 0, 0, Showing));
                break;
            }
            // Use pinned race.lua's observed intro distribution: line 0, variant 0, step 3.
            SendNames(character, secondHalf);
            character.pushPacket(new CEventUpdatePacket(secondHalf ? 3 : 0, 0, TopLane, 0, Result, 0, 0, Showing));
            break;
        }
        case Reply::PayoutBoundary:
            ShowInfo("[ChocoboPlayback] option 17 payout boundary; no reply, stop progression\n");
            return true;
        case Reply::Expired:
            ShowInfo("[ChocoboPlayback] presentation deadline expired; no reply\n");
            return true;
        case Reply::Unsupported:
            ShowInfo("[ChocoboPlayback] unsupported callback; no reply, stop progression\n");
            return true;
        case Reply::Duplicate:
            ShowInfo("[ChocoboPlayback] repeated presentation callback; no reply\n");
            return true;
        case Reply::Halted:
            return true;
    }

    character.pushPacket(new CReleasePacket(&character, RELEASE_EVENT));
    return true;
}

bool IgnoreAlternateCallback(CCharEntity& character, std::uint16_t packetId,
                             std::uint16_t eventId, std::uint16_t mode)
{
    if (!character.m_event.playback.active())
    {
        return false;
    }

    character.m_event.playback.halt();
    ShowInfo("[ChocoboPlayback] RX %03x char=%u event=%u mode=%u; unsupported callback, no reply\n",
             unsigned(packetId), character.id, unsigned(eventId), unsigned(mode));
    return true;
}

void TraceOutgoing(const CCharEntity& character, std::uint8_t* data, std::size_t length)
{
    if (!character.m_event.playback.active())
    {
        return;
    }

    for (std::size_t offset = 0; offset < length;)
    {
        CBasicPacket packet(data + offset);
        const auto size = packet.length();
        if (size < 4 || size > length - offset || size > PACKET_SIZE)
        {
            return;
        }
        const auto id = packet.id();
        if (id == 0x034 || id == 0x069 || id == 0x05C || id == 0x05D || id == 0x052)
        {
            constexpr char digits[] = "0123456789abcdef";
            char hex[PACKET_SIZE * 2 + 1]{};
            for (std::size_t i = 0; i < size; ++i)
            {
                const auto byte = data[offset + i];
                hex[2 * i] = digits[byte >> 4];
                hex[2 * i + 1] = digits[byte & 0xF];
            }
            // Logged after final batch selection and sequence assignment, before encryption/send.
            ShowInfo("[ChocoboPlayback] TX prepared char=%u id=%03x sync=%u hex=%s\n",
                     character.id, unsigned(id), unsigned(packet.sequence()), hex);
        }
        offset += size;
    }
}
}
