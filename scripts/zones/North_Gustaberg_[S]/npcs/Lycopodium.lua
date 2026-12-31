-----------------------------------
-- Area: North_Gustaberg_[S]
--  NPC: Lycopodium
-- Type: Teleport unlock point
-----------------------------------
package.loaded["scripts/zones/North_Gustaberg_[S]/TextIDs"] = nil;
require("scripts/zones/North_Gustaberg_[S]/TextIDs");

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    player:messageSpecial(LYCOPODIUM_ENTRANCED);
    if (bit.band(player:getVar("LycopodiumTeleport_Mask"), 4) == 0) then
        player:startEvent(113);
    end
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 113) then
        player:setVar("LycopodiumTeleport_Mask", bit.bor(player:getVar("LycopodiumTeleport_Mask"), 4));
    end
end;
