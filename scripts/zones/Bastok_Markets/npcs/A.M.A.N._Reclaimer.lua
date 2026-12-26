-----------------------------------
--  Area: Bastok Markets
--   NPC: A.M.A.N. Reclaimer
--  Type: Records of Eminence equipment reclamation
-----------------------------------
package.loaded["scripts/zones/Bastok_Markets/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Bastok_Markets/TextIDs");
require("scripts/globals/aman_reclaimer");

function onTrade(player,npc,trade)
    reclaimerOnTrade(player, trade, 29, RECLAIM_REFUSED, RECLAIM_NOT_PARTICIPATING);
end;

function onTrigger(player,npc)
    reclaimerOnTrigger(player, 28);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
    reclaimerOnEventFinish(player, csid, option, 29);
end;
