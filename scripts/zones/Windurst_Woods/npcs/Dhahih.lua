-----------------------------------
-- Area: Windurst Woods
-- NPC:  Dhahih
-- Nonstandard moving NPC
-- Ported from LSB ee1f794 path nodes
-----------------------------------
require("scripts/globals/pathfind");

local path =
{
    6.110, 0.000, 122.311,
    15.913, 0.000, 111.901,
    20.867, 0.000, 106.642,
    15.913, 0.000, 111.901,
};

-----------------------------------
-- onSpawn
-----------------------------------

function onSpawn(npc)
    npc:initNpcAi();
    npc:setPos(pathfind.first(path));
    onPath(npc);
end;

-----------------------------------
-- onPath
-----------------------------------

function onPath(npc)
    pathfind.patrol(npc, path);
end;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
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
