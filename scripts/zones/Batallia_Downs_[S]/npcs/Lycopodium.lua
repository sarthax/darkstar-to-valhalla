-----------------------------------
-- Area: Batallia_Downs_[S]
--  NPC: Lycopodium
-- Type: Teleport unlock point
-----------------------------------
package.loaded["scripts/zones/Batallia_Downs_[S]/TextIDs"] = nil;
require("scripts/zones/Batallia_Downs_[S]/TextIDs");

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    player:messageSpecial(LYCOPODIUM_ENTRANCED);
    if (bit.band(player:getVar("LycopodiumTeleport_Mask"), 2) == 0) then
        player:startEvent(202);
    end
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 202) then
        player:setVar("LycopodiumTeleport_Mask", bit.bor(player:getVar("LycopodiumTeleport_Mask"), 2));
    end
end;
