-----------------------------------
-- Area: Ro'Maeve
-- NPC:  qm3 (Moongate Pass QM)
-- Ported from LSB ee1f794
-- Positions from LSB (rotates after grant)
-----------------------------------
package.loaded["scripts/zones/RoMaeve/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/RoMaeve/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/npc_util");

local moongateQMLocations =
{
    { -277.651, -3.765, -17.895 },
    {  264.681,  4.000, -52.630 },
    {  278.402,  4.993,  -3.200 },
    {  151.779,  4.719,  68.553 },
    { -134.518,  4.000, 106.042 },
};

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:hasKeyItem(MOONGATE_PASS)) then
        player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
    else
        -- MOONGATE_PASS = 485 (scripts/globals/keyitems.lua)
        npcUtil.giveKeyItem(player, MOONGATE_PASS);
        npc:hideNPC(1800);
        local newPosition = npcUtil.pickNewPosition(npc:getID(), moongateQMLocations, true);
        npc:setPos(newPosition.x, newPosition.y, newPosition.z);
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
