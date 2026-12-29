-----------------------------------
-- Area: Windurst Woods
-- NPC:  Cheh Raihah
-- Member of the traveling troupe. Only appears if Windurst is in 1st and there is NOT a tie
-- !pos 13.191 2.000 -52.660 241
-----------------------------------
package.loaded["scripts/zones/Windurst_Woods/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/conquest");
require("scripts/zones/Windurst_Woods/TextIDs");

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
