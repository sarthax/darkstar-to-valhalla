-----------------------------------
-- Area: Phomiuna_Aqueducts
-- NPC:  _0rx (Oil Lamp)
-- Notes: East gallery lamp; opens Door _0rl with matching day pair.
-- !pos 104 -26 77 27
-- Ported from LSB ee1f794 scripts/zones/Phomiuna_Aqueducts/npcs/_0rx.lua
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

    player:messageSpecial(LAMP_OFFSET+2); -- water lamp
    npc:openDoor(7); -- lamp animation

    local element = VanadielDayElement();

    if (element == 2) then -- watersday
        if (GetNPCByID(DoorOffset + 7):getAnimation() == 8) then -- lamp fire open?
            GetNPCByID(DoorOffset - 2):openDoor(15); -- Open Door _0rl
        end
    elseif (element == 5) then -- lightningday
        if (GetNPCByID(DoorOffset + 2):getAnimation() == 8) then -- lamp lightning open?
            GetNPCByID(DoorOffset - 2):openDoor(15); -- Open Door _0rl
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
