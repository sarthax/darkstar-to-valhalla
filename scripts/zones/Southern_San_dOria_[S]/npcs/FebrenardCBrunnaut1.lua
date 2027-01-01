-----------------------------------
-- Area: Southern San dOria [S]
--  NPC: FebrenardCBrunnaut1
-- Default action, as in LandSandBoat
-----------------------------------

local EYES_OF_THE_GODDESS = 11802; -- The eyes of the Goddess are ever upon us. We must remain steadfast against the e

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:showText(npc, EYES_OF_THE_GODDESS);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
