/*
 * Offline C++ tests for gardenutils::SelectDebugTargets / ApplyGuardedMutation.
 * Compiles the same header the map server includes (garden_debug_select.h).
 *
 * Build + run from repository root:
 *   g++ -std=c++17 -O2 -Wall -Wextra -I. -Isrc/map \
 *     tools/tests/garden-debug-guard/test_garden_debug_select.cpp \
 *     -o /tmp/test_garden_debug_select && /tmp/test_garden_debug_select
 */

#include "utils/garden_debug_select.h"

#include <cstdio>
#include <cstdlib>
#include <map>
#include <string>
#include <utility>
#include <vector>

namespace
{
    int g_failures = 0;

    void expect(bool cond, const char* name)
    {
        if (!cond)
        {
            std::fprintf(stderr, "FAIL %s\n", name);
            ++g_failures;
        }
        else
        {
            std::printf("PASS %s\n", name);
        }
    }

    using PotKey = std::pair<uint8, uint8>;

    struct FakeWorld
    {
        // pot present => mutation counter
        std::map<PotKey, int> pots;

        std::vector<PotKey> candidates() const
        {
            std::vector<PotKey> out;
            for (const auto& kv : pots)
            {
                out.push_back(kv.first);
            }
            return out;
        }

        int totalMutations() const
        {
            int sum = 0;
            for (const auto& kv : pots)
            {
                sum += kv.second;
            }
            return sum;
        }
    };

    std::string runClean(FakeWorld& world, int32 slot, int32 container)
    {
        return gardenutils::ApplyGuardedMutation(
            world.candidates(), "clean", slot, container,
            [&](uint8 c, uint8 s) { return world.pots.find(PotKey{ c, s }) != world.pots.end(); },
            [&](uint8 c, uint8 s) { world.pots[PotKey{ c, s }] += 1; });
    }
} // namespace

int main()
{
    using gardenutils::GARDEN_FILTER_OMITTED;
    const uint8 S1 = LOC_MOGSAFE;
    const uint8 S2 = LOC_MOGSAFE2;

    // --- SelectDebugTargets: negative filters ---
    {
        std::vector<PotKey> candidates = { { S1, 3 }, { S2, 3 } };
        std::vector<PotKey> selected;
        std::string         err = gardenutils::SelectDebugTargets(candidates, "clean", -2, GARDEN_FILTER_OMITTED, selected);
        expect(err.find("invalid slot") != std::string::npos && selected.empty(), "reject-slot-minus-2");
    }
    {
        std::vector<PotKey> candidates = { { S1, 3 }, { S2, 3 } };
        std::vector<PotKey> selected;
        std::string         err = gardenutils::SelectDebugTargets(candidates, "clean", 3, -2, selected);
        expect(err.find("invalid container") != std::string::npos && selected.empty(), "reject-container-minus-2");
    }
    {
        std::vector<PotKey> candidates = { { S1, 3 } };
        std::vector<PotKey> selected;
        std::string         err = gardenutils::SelectDebugTargets(candidates, "clean", GARDEN_FILTER_OMITTED, GARDEN_FILTER_OMITTED, selected);
        expect(err.empty() && selected.size() == 1, "omitted-minus-1-wildcard-ok");
    }

    // --- Ambiguity ---
    {
        std::vector<PotKey> candidates = { { S1, 3 }, { S2, 3 } };
        std::vector<PotKey> selected;
        std::string         err = gardenutils::SelectDebugTargets(candidates, "clean", 3, GARDEN_FILTER_OMITTED, selected);
        expect(err.find("ambiguous") != std::string::npos && selected.empty(), "ambiguous-slot-only-mutate");
    }
    {
        std::vector<PotKey> candidates = { { S1, 3 }, { S2, 3 } };
        std::vector<PotKey> selected;
        std::string         err = gardenutils::SelectDebugTargets(candidates, "info", 3, GARDEN_FILTER_OMITTED, selected);
        expect(err.empty() && selected.size() == 2, "info-lists-both-safes");
    }
    {
        std::vector<PotKey> candidates = { { S1, 3 }, { S2, 3 } };
        std::vector<PotKey> selected;
        std::string         err = gardenutils::SelectDebugTargets(candidates, "clean", 3, S2, selected);
        expect(err.empty() && selected.size() == 1 && selected[0].first == S2, "disambiguate-with-container");
    }

    // --- ApplyGuardedMutation: pots unchanged on rejection ---
    {
        FakeWorld world;
        world.pots[{ S1, 3 }] = 0;
        world.pots[{ S2, 3 }] = 0;
        std::string err       = runClean(world, -2, GARDEN_FILTER_OMITTED);
        expect(err.find("invalid slot") != std::string::npos, "clean-minus-2-refused");
        expect(world.totalMutations() == 0, "pots-unchanged-after-slot-minus-2");
    }
    {
        FakeWorld world;
        world.pots[{ S1, 3 }] = 0;
        world.pots[{ S2, 3 }] = 0;
        std::string err       = runClean(world, 3, GARDEN_FILTER_OMITTED);
        expect(err.find("ambiguous") != std::string::npos, "clean-ambiguous-refused");
        expect(world.totalMutations() == 0, "pots-unchanged-after-ambiguous");
    }
    {
        FakeWorld world;
        world.pots[{ S1, 3 }] = 0;
        world.pots[{ S2, 3 }] = 0;
        std::string err       = runClean(world, 3, -5);
        expect(err.find("invalid container") != std::string::npos, "clean-bad-container-refused");
        expect(world.totalMutations() == 0, "pots-unchanged-after-bad-container");
    }

    // --- Failed precondition: selected pot disappears before mutate ---
    {
        FakeWorld world;
        world.pots[{ S1, 3 }] = 0;
        // Candidates claim S1:3 and S2:3, but hasPot only sees S1 — wait, ApplyGuardedMutation
        // uses SelectDebugTargets on candidates first. For precondition we need selection to
        // succeed then hasPot to fail. Use one-safe selection with a lying hasPot.
        auto err = gardenutils::ApplyGuardedMutation(
            std::vector<PotKey>{ { S1, 3 } }, "clean", 3, GARDEN_FILTER_OMITTED,
            [&](uint8, uint8) { return false; }, // identity gone
            [&](uint8, uint8) { world.pots[{ S1, 3 }] += 1; });
        expect(err.find("precondition failed") != std::string::npos, "precondition-failed");
        expect(world.totalMutations() == 0, "pots-unchanged-after-precondition-fail");
    }

    // --- Success path still mutates exactly once ---
    {
        FakeWorld world;
        world.pots[{ S1, 3 }] = 0;
        std::string err       = runClean(world, 3, GARDEN_FILTER_OMITTED);
        expect(err.empty(), "clean-one-safe-ok");
        expect(world.pots[{ S1, 3 }] == 1 && world.totalMutations() == 1, "clean-one-safe-mutated-once");
    }

    if (g_failures != 0)
    {
        std::fprintf(stderr, "%d failure(s)\n", g_failures);
        return 1;
    }
    std::printf("PASS all garden_debug_select C++ cases\n");
    return 0;
}
