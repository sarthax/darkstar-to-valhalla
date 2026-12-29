-----------------------------------
-- Area: Windurst Waters
-- NPC:  Kyokyo
-- Nonstandard moving NPC
-- Ported from LSB ee1f794 path nodes
-----------------------------------
require("scripts/globals/pathfind");

local path =
{
    -208.588, -3.000, -61.340,
    -213.073, -3.000, -58.185,
    -211.882, -3.000, -64.415,
    -213.073, -3.000, -58.185,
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
