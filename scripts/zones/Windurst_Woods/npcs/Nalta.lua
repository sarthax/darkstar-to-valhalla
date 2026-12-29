-----------------------------------
-- Area: Windurst Woods
-- NPC:  Nalta
-- Member of the traveling troupe. Only appears if Windurst is in 1st and there is NOT a tie
-- !pos 19.140 2.000 -51.297 241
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
