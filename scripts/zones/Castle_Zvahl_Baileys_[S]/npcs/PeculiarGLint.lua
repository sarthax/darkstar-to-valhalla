-----------------------------------
-- Area: Castle Zvahl Baileys [S]
-- NPC:  Peculiar Glint
-- !pos 179.439 -24.056 100.032 138
-- npc id 17343242 (sql/npc_list.sql) name PeculiarGLint
-- WotG33 Into the Beast's Maw CS 2 (LSB 33_Into_the_Beasts_Maw)
-----------------------------------
package.loaded["scripts/zones/Castle_Zvahl_Baileys_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Castle_Zvahl_Baileys_[S]/TextIDs");
require("scripts/globals/missions");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == INTO_THE_BEAST_S_MAW and player:getVar("IntoTheBeastsMaw") == 1) then
        -- Ghoyu instance entry (event 6) is TODO; CS 2 advances to status 2.
        player:startEvent(2, 53, 23, 1756, 0, 0, 16384001, 0, 0);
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
    if (csid == 2) then
        player:setVar("IntoTheBeastsMaw", 2);
        player:setPos(183.405, -24.041, 100.041, 126, 138);
    end
end;
