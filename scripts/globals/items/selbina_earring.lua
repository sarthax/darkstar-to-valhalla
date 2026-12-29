-----------------------------------------
-- ID: 16043
-- Item: Selbina Earring
-- Enchantment: Teleport (Selbina)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/selbina_earring.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_SELBINA_EARRING)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_SELBINA_EARRING,0,1);
end;
