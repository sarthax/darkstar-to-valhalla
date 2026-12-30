-----------------------------------------
-- ID: 13181
-- Item: Federation Stables Scarf
-- Teleports to Chocobo Stables (Windurst)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/federation_stables_scarf.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_CHOCO_WINDURST)
-- Visit check: DSP isZoneVisited (LSB hasVisitedZone) zone 241.
-----------------------------------------

require("scripts/globals/status");
require("scripts/globals/teleports");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:isZoneVisited(241) == false) then
        result = 56;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_CHOCO_WINDURST,0,1);
end;
