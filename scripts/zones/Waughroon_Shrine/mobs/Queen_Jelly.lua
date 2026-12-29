-----------------------------------
-- Area: Waughroon Shrine
--  MOB: Queen Jelly
-- BCNM: Royal Jelly
-- Mirrors LandSandBoat scripts/zones/Waughroon_Shrine/mobs/Queen_Jelly.lua
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_SLEEPRES, 100);
    mob:setMod(MOD_LULLABYRES, 100);
end;

function onMobSpawn(mob)
    mob:setMod(MOD_REGEN, 5);
end;

function onMobDeath(mob, player, isKiller)
    if (isKiller) then
        mob:setLocalVar("elementChosen", 0);
        local battlefield = mob:getBattlefield();
        if (battlefield ~= nil) then
            battlefield:win();
        end
    end
end;
