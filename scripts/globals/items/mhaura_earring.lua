-----------------------------------------
-- ID: 16044
-- Item: Mhaura Earring
-- Enchantment: Teleport (Mhaura)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/mhaura_earring.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_MHAURA_EARRING)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_MHAURA_EARRING,0,1);
end;
