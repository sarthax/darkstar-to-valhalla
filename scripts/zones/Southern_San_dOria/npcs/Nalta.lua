-----------------------------------
-- Area: Southern San d'Oria
-- NPC:  Nalta
-- Member of the traveling troupe. Only appears if Bastok is in 1st and there is NOT a tie
-- !pos -19.124 1.999 -9.530 230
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
