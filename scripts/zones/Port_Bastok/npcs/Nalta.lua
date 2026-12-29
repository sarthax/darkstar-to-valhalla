-----------------------------------
-- Area: Port Bastok
-- NPC:  Nalta
-- Member of the traveling troupe. Only appears if Bastok is in 1st and there is NOT a tie
-- !pos 91.397 8.499 -58.794 236
-----------------------------------
package.loaded["scripts/zones/Port_Bastok/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/conquest");
require("scripts/zones/Port_Bastok/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local pNation = player:getNation();

    if (pNation == NATION_SANDORIA) then
        player:showText(npc, NALTA_SANDY_CIT);
    else
        player:showText(npc, NALTA_NOT_SANDY_CIT);
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
end;
