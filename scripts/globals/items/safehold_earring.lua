-----------------------------------------
-- ID: 16048
-- Item: Safehold Earring
-- Enchantment: Teleport (Tavnazian Safehold)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/safehold_earring.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_SAFEHOLD_EARRING)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_SAFEHOLD_EARRING,0,1);
end;
