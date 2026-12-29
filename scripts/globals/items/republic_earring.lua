-----------------------------------------
-- ID: 16040
-- Item: Republic Earring
-- Enchantment: Teleport (Bastok Markets)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/republic_earring.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_REPUBLIC_EARRING)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_REPUBLIC_EARRING,0,1);
end;
