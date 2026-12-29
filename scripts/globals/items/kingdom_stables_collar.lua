-----------------------------------------
-- ID: 13179
-- Item: Kingdom Stables Collar
-- Teleports to Chocobo Stables (San d'Oria)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/kingdom_stables_collar.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_CHOCO_SANDORIA)
-- Visit check: DSP isZoneVisited (LSB hasVisitedZone) zone 230.
-----------------------------------------

require("scripts/globals/status");
require("scripts/globals/teleports");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:isZoneVisited(230) == false) then
        result = 56;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_CHOCO_SANDORIA,0,1);
end;
