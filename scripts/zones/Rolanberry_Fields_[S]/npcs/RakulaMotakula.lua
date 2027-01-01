-----------------------------------
-- Area: Rolanberry Fields [S]
--  NPC: RakulaMotakula
-- Default action, as in LandSandBoat
-----------------------------------

local I_CANNOT_HELP_YOU_NOW = 7217; -- I cannot help you now. I have other orders to carry out.

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:messageSpecial(I_CANNOT_HELP_YOU_NOW);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
