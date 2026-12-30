-----------------------------------------
-- ID: 4188
-- Item: Bastok Markets Gate Glyph
-- Transports the user to the city gate
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/bastok_markets_gate_glyph.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_BASTOK_MARKETS_GLYPH)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_BASTOK_MARKETS_GLYPH,0,1);
end;
