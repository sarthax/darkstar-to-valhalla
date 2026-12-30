-----------------------------------------
-- ID: 4190
-- Item: Eastern San d'Oria Gate Glyph
-- Transports the user to the city gate
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/eastern_san_doria_gate_glyph.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_EAST_SANDY_GLYPH)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_EAST_SANDY_GLYPH,0,1);
end;
