-----------------------------------------
-- ID: 16041
-- Item: Federation Earring
-- Enchantment: Teleport (Windurst Waters)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/federation_earring.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_FEDERATION_EARRING)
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
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_FEDERATION_EARRING,0,1);
end;
