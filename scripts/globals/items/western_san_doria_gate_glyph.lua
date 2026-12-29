-----------------------------------------
-- ID: 4191
-- Item: Western San d'Oria Gate Glyph
-- Transports the user to the city gate
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/western_san_doria_gate_glyph.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_WEST_SANDY_GLYPH)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_WEST_SANDY_GLYPH,0,1);
end;
