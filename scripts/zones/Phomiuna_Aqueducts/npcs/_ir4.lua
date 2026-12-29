-----------------------------------
-- Area: Phomiuna_Aqueducts
-- NPC:  _ir4 (Oil Lamp)
-- Notes: East gallery lamp; opens Door _0rl with matching day pair.
-- !pos 104 -26 43 27
-- Ported from LSB ee1f794 scripts/zones/Phomiuna_Aqueducts/npcs/_ir4.lua
-----------------------------------
package.loaded["scripts/zones/Phomiuna_Aqueducts/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Phomiuna_Aqueducts/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local DoorOffset = npc:getID();

    player:messageSpecial(LAMP_OFFSET); -- fire lamp
    npc:openDoor(7); -- lamp animation

    local element = VanadielDayElement();

    if (element == 0) then -- firesday
        if (GetNPCByID(DoorOffset - 6):getAnimation() == 8) then -- ice lamp open?
            GetNPCByID(DoorOffset - 9):openDoor(15); -- Door _0rl
        end
    elseif (element == 2) then -- watersday
        if (GetNPCByID(DoorOffset - 5):getAnimation() == 8) then -- water lamp open?
            GetNPCByID(DoorOffset - 9):openDoor(15); -- Door _0rl
        end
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
