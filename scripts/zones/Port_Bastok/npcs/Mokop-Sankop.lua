-----------------------------------
-- Area: Port Bastok
-- NPC:  Mokop-Sankop
-- Member of the traveling troupe. Only appears if Bastok is in 1st and there is NOT a tie
-- !pos 104.232 8.499 -63.834 236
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

    if (pNation == NATION_BASTOK) then
        player:showText(npc, MOKOP_BASTOK_CIT);
    else
        player:showText(npc, MOKOP_NOT_BASTOK_CIT);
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
