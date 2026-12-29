-----------------------------------
-- Area: Phomiuna_Aqueducts
-- NPC:  _ir0 (Oil Lamp)
-- Notes: East gallery lamp; opens Door _0rl with matching day pair.
-- !pos 104 -26 63 27
-- Ported from LSB ee1f794 scripts/zones/Phomiuna_Aqueducts/npcs/_ir0.lua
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

    player:messageSpecial(LAMP_OFFSET+6); -- light lamp
    npc:openDoor(7); -- lamp animation

    local element = VanadielDayElement();

    if (element == 6 or element == 7) then -- lightsday or darksday
        if (GetNPCByID(DoorOffset + 1):getAnimation() == 8) then -- lamp dark open?
            GetNPCByID(DoorOffset - 5):openDoor(15); -- Open Door _0rl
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
