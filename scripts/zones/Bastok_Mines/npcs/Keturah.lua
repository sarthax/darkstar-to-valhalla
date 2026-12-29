-----------------------------------
-- Area: Bastok Mines
-- NPC:  Keturah
-- !pos 26.761 0.871 -89.687 234
-----------------------------------

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- CSID 546 from LSB ee1f794 scripts/zones/Bastok_Mines/npcs/Keturah.lua
    player:startEvent(546, VanadielTime(), 0, 5);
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
