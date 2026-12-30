-----------------------------------
-- Area: Den of Rancor
-- NPC:  Altar of Rancor (flame of blue rancor)
-- Ported from LSB ee1f794
-- !pos 400.880 22.830 359.636 160
-----------------------------------
package.loaded["scripts/zones/Den_of_Rancor/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Den_of_Rancor/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    -- Trade Unlit Lantern (1138) for Flame of Blue Rancor (1141)
    -- ids: sql/item_basic.sql
    if (trade:hasItemQty(1138,1) and trade:getItemCount() == 1) then
        player:tradeComplete();
        player:addItem(1141);
        player:messageSpecial(ITEM_OBTAINED,1141); -- Flame of Blue Rancor
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- LANTERN_OFFSET+13: You could use this flame to light an unlit lantern.
    player:messageSpecial(LANTERN_OFFSET + 13, 1141, 1138);
end;
