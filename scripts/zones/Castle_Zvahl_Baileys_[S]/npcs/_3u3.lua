-----------------------------------
-- Area: Castle Zvahl Baileys [S]
-- NPC:  _3u3 (Iron Bar Gate)
-- Ported from LSB ee1f794 scripts/zones/Castle_Zvahl_Baileys_[S]/npcs/_3u3.lua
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
    npc:openDoor(18);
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
