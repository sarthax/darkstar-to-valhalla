-----------------------------------
-- Area: Port Bastok
-- NPC:  Cheh Raihah
-- Member of the traveling troupe. Only appears if Bastok is in 1st and there is NOT a tie
-- !pos 100.581 8.499 -63.472 236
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

    if (pNation == NATION_WINDURST) then
        player:showText(npc, CHEH_WINDY_CIT);
    else
        player:showText(npc, CHEH_NOT_WINDY_CIT);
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
