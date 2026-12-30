-----------------------------------------
-- ID: 4189
-- Item: Port Bastok Gate Glyph
-- Transports the user to the city gate
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/port_bastok_gate_glyph.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_PORT_BASTOK_GLYPH)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_PORT_BASTOK_GLYPH,0,1);
end;
