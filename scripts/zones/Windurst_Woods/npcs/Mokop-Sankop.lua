-----------------------------------
-- Area: Windurst Woods
-- NPC:  Mokop-Sankop
-- Member of the traveling troupe. Only appears if Windurst is in 1st and there is NOT a tie
-- !pos 11.542 2.050 -53.217 241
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
        player:showText(npc, MOKOP_WINDY_CIT);
    else
        player:showText(npc, MOKOP_NOT_WINDY_CIT);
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
