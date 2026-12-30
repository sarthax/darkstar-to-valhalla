-----------------------------------
-- Area: Batallia Downs [S]
-- NPC:  Underpass Hatch
-- !pos 314.083 -1.160 -181.455 84
-- npc id 17122263 (sql/npc_list.sql) name UnderpassHatch
-- WotG14 A Nation on the Brink (LSB 14_A_Nation_on_the_Brink CS 3)
-----------------------------------
package.loaded["scripts/zones/Batallia_Downs_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Batallia_Downs_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == A_NATION_ON_THE_BRINK and player:hasKeyItem(UNDERPASS_HATCH_KEY)) then
        -- Instance entry into Everbloom Hollow is TODO (not in LSB committed instance data).
        -- CS 3 advances status to 1 (ready for instance) per LSB.
        player:startEvent(3, 24, 5, 0, 120, 0, 0, 0, 0);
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
    if (csid == 3) then
        player:setVar("NationOnTheBrink", 1);
        -- TODO: Everbloom Hollow mission instance win sets NationOnTheBrink=2 and returns to Batallia.
    end
end;
