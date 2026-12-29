-----------------------------------
-- Area: Temple of Uggalepih
-- NPC:  _mf6 (Granite Door)
-- Notes: Opens with Uggalepih Key
-- !pos -208 -1.899 -20 159
-- Ported from LSB ee1f794 (file _mf6.lua; key door at this spawn)
-----------------------------------
package.loaded["scripts/zones/Temple_of_Uggalepih/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Temple_of_Uggalepih/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    if (trade:hasItemQty(1136,1) and trade:getItemCount() == 1) then -- Uggalepih Key
        player:tradeComplete();
        player:messageSpecial(YOUR_KEY_BREAKS,0000,1136);
        npc:openDoor(6.5);
    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    if (player:getXPos() >= -208) then
        player:messageSpecial(THE_DOOR_IS_LOCKED,1136);
    else
        npc:openDoor(11); -- free side
    end

    return 1;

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
