-----------------------------------
-- Area: Bastok Markets [S]
--  NPC: _2f0
-- Default action, as in LandSandBoat
-----------------------------------

local GATE_IS_LOCKED = 7195; -- The gate is locked.

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:messageSpecial(GATE_IS_LOCKED);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
