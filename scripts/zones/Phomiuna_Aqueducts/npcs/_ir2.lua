-----------------------------------
-- Area: Phomiuna_Aqueducts
-- NPC:  _ir2 (Oil Lamp)
-- Notes: East gallery lamp; opens Door _0rl with matching day pair.
-- !pos 104 -26 53 27
-- Ported from LSB ee1f794 scripts/zones/Phomiuna_Aqueducts/npcs/_ir2.lua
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

    player:messageSpecial(LAMP_OFFSET+1); -- earth lamp
    npc:openDoor(7); -- lamp animation

    local element = VanadielDayElement();

    if (element == 3) then -- windsday
        if (GetNPCByID(DoorOffset + 1):getAnimation() == 8) then -- lamp wind open?
            GetNPCByID(DoorOffset - 7):openDoor(15); -- Open Door _0rl
        end
    elseif (element == 1) then -- earthsday
        if (GetNPCByID(DoorOffset - 3):getAnimation() == 8) then -- lamp lightning open?
            GetNPCByID(DoorOffset - 7):openDoor(15); -- Open Door _0rl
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
