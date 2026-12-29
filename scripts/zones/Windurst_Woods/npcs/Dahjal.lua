-----------------------------------
-- Area: Windurst Woods
-- NPC:  Dahjal
-- Member of the traveling troupe. Only appears if Windurst is in 1st and there is NOT a tie
-- !pos 11.639 2.267 -57.706 241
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

    if (pNation == NATION_BASTOK) then
        player:showText(npc, DAHJAL_BASTOK_CIT);
    else
        player:showText(npc, DAHJAL_NOT_BASTOK_CIT);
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
