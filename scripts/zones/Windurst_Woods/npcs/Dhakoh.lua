-----------------------------------
-- Area: Windurst Woods
-- NPC:  Dhakoh
-- Nonstandard moving NPC
-- Ported from LSB ee1f794 path nodes
-----------------------------------
require("scripts/globals/pathfind");

local path =
{
    -22.980, -0.090, 96.793,
    -20.951, -0.294, 103.448,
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
