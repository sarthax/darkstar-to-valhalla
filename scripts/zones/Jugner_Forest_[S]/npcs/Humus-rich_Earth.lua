-----------------------------------
-- Area: Jugner Forest [S]
-- NPC: Humus-rich Earth (17114013)
-- Planting messages omitted: no DSP text IDs are available.
-- Ported from LandSandBoat ee1f794
-----------------------------------
require("scripts/globals/missions");

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 2 and trade:hasItemQty(2728, 1) and trade:getItemCount() == 1) then
        player:tradeComplete();
        player:setVar("Wotg10Status", 3);
        return;
    end
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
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
