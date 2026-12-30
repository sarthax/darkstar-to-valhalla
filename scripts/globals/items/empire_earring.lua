-----------------------------------------
-- ID: 16049
-- Item: Empire Earring
-- Enchantment: Teleport (Aht Urhgan Whitegate)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/empire_earring.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_EMPIRE_EARRING)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_EMPIRE_EARRING,0,1);
end;
