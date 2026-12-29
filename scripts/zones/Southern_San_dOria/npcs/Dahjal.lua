-----------------------------------
-- Area: Southern San d'Oria
-- NPC:  Dahjal
-- Member of the traveling troupe. Only appears if Bastok is in 1st and there is NOT a tie
-- !pos 177.985 -8.800 177.646 230
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/conquest");
require("scripts/zones/Southern_San_dOria/TextIDs");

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
