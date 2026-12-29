-----------------------------------
-- Area: Windurst Woods
-- NPC:  Dhakih
-- Nonstandard moving NPC
-- Ported from LSB ee1f794 path nodes
-----------------------------------
require("scripts/globals/pathfind");

local path =
{
    -4.010, 0.000, 79.261,
    3.596, 0.000, 78.553,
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
    pathfind.patrol(npc, path, PATHFLAG_RUN);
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
