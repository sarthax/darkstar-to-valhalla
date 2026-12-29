-----------------------------------------
-- ID: 16039
-- Item: Kingdom Earring
-- Enchantment: Teleport (Southern San d'Oria)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/kingdom_earring.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_KINGDOM_EARRING)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_KINGDOM_EARRING,0,1);
end;
