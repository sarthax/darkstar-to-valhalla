-----------------------------------------
-- ID: 4194
-- Item: Port Windurst Gate Glyph
-- Transports the user to the city gate
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/port_windurst_gate_glyph.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_PORT_WINDY_GLYPH)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_PORT_WINDY_GLYPH,0,1);
end;
