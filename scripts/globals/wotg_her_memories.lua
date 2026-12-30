-----------------------------------
-- WotG41 Her Memories helpers
-- LSB: scripts/missions/wotg/helpers.lua checkMemoryFragments @ ee1f794
-- Completes HER_MEMORIES → FORGET_ME_NOT when all 4 large fragments held.
-- Fragment acquisition is via Crystal War "Her Memories" subquests (LSB);
-- those quest scripts are not in DSP yet — call this when a fragment is granted.
-----------------------------------

require("scripts/globals/missions");
require("scripts/globals/keyitems");

wotg_her_memories = wotg_her_memories or {};

local FRAGMENTS =
{
    LARGE_MEMORY_FRAGMENT1,
    LARGE_MEMORY_FRAGMENT2,
    LARGE_MEMORY_FRAGMENT3,
    LARGE_MEMORY_FRAGMENT4,
};

function wotg_her_memories.checkMemoryFragments(player)
    if (player:getCurrentMission(WOTG) ~= HER_MEMORIES) then
        return false;
    end

    local numFragments = 0;
    for i = 1, #FRAGMENTS do
        if (player:hasKeyItem(FRAGMENTS[i])) then
            numFragments = numFragments + 1;
        end
    end

    if (numFragments < 4) then
        return false;
    end

    player:completeMission(WOTG, HER_MEMORIES);
    player:addMission(WOTG, FORGET_ME_NOT);
    return true;
end;
