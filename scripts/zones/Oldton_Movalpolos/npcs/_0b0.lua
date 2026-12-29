-----------------------------------
-- Area: Oldton_Movalpolos
-- NPC:  _0b0 (Rusty Lever)
-- Ported from LSB ee1f794 scripts/zones/Oldton_Movalpolos/npcs/_0b0.lua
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
    local gate = GetNPCByID(npc:getID() + 3);
    if (gate == nil) then
        return;
    end
    npc:openDoor(30);
    gate:closeDoor(30);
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
