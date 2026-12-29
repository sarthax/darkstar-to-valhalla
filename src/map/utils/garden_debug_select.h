/*
===========================================================================

  Copyright (c) 2010-2018 Darkstar Dev Teams

  Pure !garden debug selection policy (sarthax#60 / GARD-09).
  Header-only so tools/tests/garden-debug-guard can compile the same code
  the map server uses, without linking CharEntity / SQL.

===========================================================================
*/

#ifndef _GARDEN_DEBUG_SELECT_H
#define _GARDEN_DEBUG_SELECT_H

#include "../item_container.h"

#include <string>
#include <utility>
#include <vector>

namespace gardenutils
{
    // Lua/C++ omitted filter: only this exact value means "no filter".
    // Any other negative is rejected (slot -2 must not act like a wildcard).
    constexpr int32 GARDEN_FILTER_OMITTED = -1;

    inline bool IsReadOnlyGardenAction(const std::string& action)
    {
        return action == "info" || action == "results";
    }

    // candidates are already known flowerpot (container,slot) locations.
    // On success, outSelected receives the pots that may be mutated / listed.
    // Returns empty string on success, or a stable error message on refusal.
    inline std::string SelectDebugTargets(const std::vector<std::pair<uint8, uint8>>& candidates, const std::string& action,
                                          int32 slotFilter, int32 containerFilter, std::vector<std::pair<uint8, uint8>>& outSelected)
    {
        outSelected.clear();

        if (slotFilter != GARDEN_FILTER_OMITTED && slotFilter < 0)
        {
            return "invalid slot: only omitted filter (-1) may be negative";
        }
        if (containerFilter != GARDEN_FILTER_OMITTED && containerFilter < 0)
        {
            return "invalid container: only omitted filter (-1) may be negative";
        }
        if (containerFilter != GARDEN_FILTER_OMITTED && containerFilter != (int32)LOC_MOGSAFE && containerFilter != (int32)LOC_MOGSAFE2)
        {
            return "invalid container: use 1 (Mog Safe) or 9 (Mog Safe 2)";
        }
        if (slotFilter != GARDEN_FILTER_OMITTED && slotFilter > (int32)MAX_CONTAINER_SIZE)
        {
            return "invalid slot: out of bounds";
        }

        for (const auto& key : candidates)
        {
            uint8 containerID = key.first;
            uint8 slotID      = key.second;
            if (containerID != LOC_MOGSAFE && containerID != LOC_MOGSAFE2)
            {
                continue;
            }
            if (containerFilter != GARDEN_FILTER_OMITTED && containerFilter != (int32)containerID)
            {
                continue;
            }
            if (slotFilter != GARDEN_FILTER_OMITTED && slotFilter != (int32)slotID)
            {
                continue;
            }
            outSelected.push_back(key);
        }

        // Mutating actions with a legacy numeric-slot-only filter must resolve to
        // exactly one (container,slot). Never mutate both Safes silently.
        if (!IsReadOnlyGardenAction(action) && slotFilter != GARDEN_FILTER_OMITTED && containerFilter == GARDEN_FILTER_OMITTED)
        {
            if (outSelected.size() > 1)
            {
                outSelected.clear();
                return "ambiguous slot: pots exist in more than one Safe; pass container (1 or 9) with the slot";
            }
        }

        if (outSelected.empty())
        {
            return "no flowerpot found in Mog Safe / Safe 2 (or slot/container filter matched nothing)";
        }
        return "";
    }

    // Same control flow as DebugCommand's select → precondition → mutate path,
    // for offline tests that assert pots are unchanged when a command is refused.
    template <typename HasPot, typename MutatePot>
    inline std::string ApplyGuardedMutation(const std::vector<std::pair<uint8, uint8>>& candidates, const std::string& action, int32 slotFilter,
                                            int32 containerFilter, HasPot hasPot, MutatePot mutatePot)
    {
        std::vector<std::pair<uint8, uint8>> selected;
        std::string                          selectError = SelectDebugTargets(candidates, action, slotFilter, containerFilter, selected);
        if (!selectError.empty())
        {
            return selectError;
        }

        if (!IsReadOnlyGardenAction(action))
        {
            for (const auto& key : selected)
            {
                if (!hasPot(key.first, key.second))
                {
                    return "precondition failed: pot identity missing before mutation; no state changed";
                }
            }
            for (const auto& key : selected)
            {
                mutatePot(key.first, key.second);
            }
        }
        return "";
    }
} // namespace gardenutils

#endif // _GARDEN_DEBUG_SELECT_H
