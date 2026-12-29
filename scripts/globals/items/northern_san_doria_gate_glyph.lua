-----------------------------------------
-- ID: 4192
-- Item: Northern San d'Oria Gate Glyph
-- Transports the user to the city gate
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/northern_san_doria_gate_glyph.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_NORTH_SANDY_GLYPH)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_NORTH_SANDY_GLYPH,0,1);
end;
