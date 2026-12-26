-----------------------------------
--  Area: Southern San dOria
--   NPC: A.M.A.N. Reclaimer
--  Type: Records of Eminence equipment reclamation
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Southern_San_dOria/TextIDs");
require("scripts/globals/aman_reclaimer");

function onTrade(player,npc,trade)
    reclaimerOnTrade(player, trade, 3546, RECLAIM_REFUSED, RECLAIM_NOT_PARTICIPATING);
end;

function onTrigger(player,npc)
    reclaimerOnTrigger(player, 3545);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
    reclaimerOnEventFinish(player, csid, option, 3546);
end;
