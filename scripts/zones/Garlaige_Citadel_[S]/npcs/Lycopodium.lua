-----------------------------------
-- Area: Garlaige_Citadel_[S]
--  NPC: Lycopodium
-- Type: Teleport unlock point
-----------------------------------
package.loaded["scripts/zones/Garlaige_Citadel_[S]/TextIDs"] = nil;
require("scripts/zones/Garlaige_Citadel_[S]/TextIDs");

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    player:messageSpecial(LYCOPODIUM_ENTRANCED);
    if (bit.band(player:getVar("LycopodiumTeleport_Mask"), 1) == 0) then
        player:startEvent(30);
    end
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 30) then
        player:setVar("LycopodiumTeleport_Mask", bit.bor(player:getVar("LycopodiumTeleport_Mask"), 1));
    end
end;
