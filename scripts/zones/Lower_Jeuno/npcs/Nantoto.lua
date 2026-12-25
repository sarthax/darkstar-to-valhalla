-----------------------------------
-- Area: Lower Jeuno
-- NPC: Nantoto
-- Records of Eminence quests
-- !pos -46.4 0 -49.5 245
-----------------------------------
package.loaded["scripts/zones/Lower_Jeuno/TextIDs"] = nil;
require("scripts/zones/Lower_Jeuno/TextIDs");
require("scripts/globals/nantoto");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    nantotoOnTrigger(player);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option,npc)
    nantotoOnEventFinish(player, npc, csid, option);
end;
