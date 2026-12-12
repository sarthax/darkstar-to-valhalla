#pragma once

#include <chrono>
#include <cstddef>
#include <cstdint>

class CCharEntity;

namespace chocobo_playback
{
constexpr std::uint16_t EventId = 210;
constexpr std::uint16_t StartFlags = 9;
constexpr std::uint32_t CharacterId = 21829;
constexpr std::uint32_t Filler = 10;
constexpr std::uint32_t Showing = static_cast<std::uint32_t>(-5);

// Pinned LSB schedule: race 4 has grade C4 (15) and color/counter 0.
constexpr std::uint32_t DisplayId = (15u << 18) | 4u;
constexpr std::uint32_t Counter = 0;
using Clock = std::chrono::steady_clock;
constexpr auto PlaybackLimit = std::chrono::seconds(240);

class OneShot
{
public:
    bool consume(bool enabled, int gmLevel, std::uint32_t characterId, bool inCircuit,
                 bool idle, float x, float y, float z)
    {
        // Pinned LSB broadcast.lua grandstand filter.
        const bool grandstand = x >= -125 && x <= -5 && y >= -20 && y <= -9 && z >= -145 && z <= -98;
        if (!enabled || gmLevel < 1 || characterId != CharacterId || !inCircuit || !idle ||
            !grandstand || used)
        {
            return false;
        }

        used = true;
        return true;
    }

private:
    bool used = false; // The process must be restarted to rearm, even after logout.
};

enum class Reply
{
    Halted,
    Finish,
    Intro,
    FirstHalf,
    SecondHalf,
    PayoutBoundary,
    Unsupported,
    Duplicate,
    Expired,
};

// Stored inside the ordinary event record, never in character persistence.
class Session
{
public:
    bool active() const { return deadline != Clock::time_point{}; }
    void begin(Clock::time_point now) { deadline = now + PlaybackLimit; }

    Reply callback(Clock::time_point now, std::uint16_t eventId, std::uint16_t mode, std::uint32_t option)
    {
        if (eventId == EventId && mode == 0)
        {
            return Reply::Finish;
        }
        if (eventId == EventId && mode == 1 && option == 17)
        {
            halted = true;
            return Reply::PayoutBoundary;
        }
        if (halted)
        {
            return Reply::Halted;
        }
        if (now >= deadline)
        {
            halted = true;
            return Reply::Expired;
        }
        if (eventId == EventId && mode == 1)
        {
            switch (option)
            {
                case 5:   return once(1, Reply::Intro);
                case 274: return once(2, Reply::FirstHalf);
                case 530: return once(4, Reply::SecondHalf);
            }
        }

        halted = true;
        return Reply::Unsupported;
    }

    void halt() { halted = true; }

private:
    Reply once(std::uint8_t bit, Reply reply)
    {
        if (replied & bit)
        {
            return Reply::Duplicate;
        }
        replied |= bit;
        return reply;
    }

    Clock::time_point deadline{};
    std::uint8_t replied = 0;
    bool halted = false;
};

void HandleCommand(CCharEntity& character, bool hasArguments);
bool HandleEventCallback(CCharEntity& character, std::uint16_t eventId, std::uint16_t mode,
                         std::uint32_t option);
bool IgnoreAlternateCallback(CCharEntity& character, std::uint16_t packetId,
                             std::uint16_t eventId, std::uint16_t mode);
void TraceOutgoing(const CCharEntity& character, std::uint8_t* data, std::size_t length);
}
