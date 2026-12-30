-----------------------------------------
-- ID: 16047
-- Item: Norg Earring
-- Enchantment: Teleport (Norg)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/norg_earring.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_NORG_EARRING)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_NORG_EARRING,0,1);
end;
