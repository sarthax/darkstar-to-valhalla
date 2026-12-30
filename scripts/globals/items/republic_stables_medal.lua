-----------------------------------------
-- ID: 13180
-- Item: Republic Stables Medal
-- Teleports to Chocobo Stables (Bastok)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/republic_stables_medal.lua
-- Destination: scripts/globals/teleports.lua (TELEPORT_CHOCO_BASTOK)
-- Visit check: DSP isZoneVisited (LSB hasVisitedZone) zone 234.
-----------------------------------------

require("scripts/globals/status");
require("scripts/globals/teleports");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:isZoneVisited(234) == false) then
        result = 56;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_CHOCO_BASTOK,0,1);
end;
