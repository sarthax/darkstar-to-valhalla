-----------------------------------
-- Area: Chamber of Oracles
-- NPC:  _4o0 (Cermet Door / Exit)
-- Involved in Zilart Mission 7
-- Ported from LSB ee1f794
-----------------------------------
require("scripts/globals/keyitems");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- PRISMATIC_FRAGMENT = 247 (scripts/globals/keyitems.lua)
    if (player:hasKeyItem(PRISMATIC_FRAGMENT)) then
        player:startEvent(2, PRISMATIC_FRAGMENT, 300, 200, 100, 168);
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
