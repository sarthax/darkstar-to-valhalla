-----------------------------------
--  Area: Windurst Woods
--   NPC: A.M.A.N. Reclaimer
--  Type: Records of Eminence equipment reclamation
-----------------------------------
package.loaded["scripts/zones/Windurst_Woods/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Windurst_Woods/TextIDs");
require("scripts/globals/aman_reclaimer");

function onTrade(player,npc,trade)
    reclaimerOnTrade(player, trade, 892, RECLAIM_REFUSED, RECLAIM_NOT_PARTICIPATING);
end;

function onTrigger(player,npc)
    reclaimerOnTrigger(player, 891);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
    reclaimerOnEventFinish(player, csid, option, 892);
end;
