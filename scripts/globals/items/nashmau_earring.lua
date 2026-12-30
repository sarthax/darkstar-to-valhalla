-----------------------------------------
-- ID: 16050
-- Item: Nashmau Earring
-- Enchantment: Teleport (Nashmau)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/nashmau_earring.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_NASHMAU_EARRING)
-----------------------------------------

require("scripts/globals/status");
require("scripts/globals/teleports");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    return 0;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_NASHMAU_EARRING,0,1);
end;
