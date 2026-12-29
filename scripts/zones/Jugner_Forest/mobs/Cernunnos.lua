-----------------------------------
-- Area: Jugner Forest
-- NM: Cernunnos (17203677)
-- Ported from LandSandBoat ee1f794
-----------------------------------
require("scripts/globals/missions");

function onMobDeath(mob, player, isKiller)
    if (player ~= nil and player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 4) then
        player:setLocalVar("Wotg10Defeated", 1);
    end
end;
