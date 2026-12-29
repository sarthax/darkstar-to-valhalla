-----------------------------------
-- WotG50 Fork in the Road helpers
-- KI ids from scripts/globals/keyitems.lua; completion flow from LSB 50_Fork_in_the_Road.lua
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/missions");

wotg_fork = wotg_fork or {};

local dawndrops = {
    JUGNER_DAWNDROP,
    LA_VAULE_DAWNDROP,
    SANDORIA_DAWNDROP,
    BEAUCEDINE_DAWNDROP,
    XARCABARD_DAWNDROP,
    THRONE_ROOM_DAWNDROP,
    WALK_OF_ECHOES_DAWNDROP,
};

-- Call after granting the zone's dawndrop KI. Completes mission when all 7 are held.
function wotg_fork.afterDawndrop(player)
    if (player:getCurrentMission(WOTG) ~= FORK_IN_THE_ROAD) then
        return;
    end

    local count = 0;
    for _, ki in ipairs(dawndrops) do
        if (player:hasKeyItem(ki)) then
            count = count + 1;
        end
    end

    if (count >= 7) then
        for _, ki in ipairs(dawndrops) do
            player:delKeyItem(ki);
        end
        player:delKeyItem(RONFAURE_DAWNDROP);
        player:addKeyItem(PRIMAL_GLOW);
        player:messageSpecial(KEYITEM_OBTAINED, PRIMAL_GLOW);
        -- TODO(ID needs Claude lookup): GATHERED_DAWNDROPS_LIGHT / RETRACED_ALL_JUNCTIONS zone TextIDs
        player:completeMission(WOTG, FORK_IN_THE_ROAD);
        player:addMission(WOTG, MAIDEN_OF_THE_DUSK);
    end
end;
