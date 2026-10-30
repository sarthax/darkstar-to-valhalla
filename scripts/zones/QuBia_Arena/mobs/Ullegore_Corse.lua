-----------------------------------
-- Area: Qu'Bia Arena
--  NM:  Ullegore (Corse form) -- Mumor's Encore phase 1
-- Death hands over to the Elvaan form (17621561) with shared hate.
-----------------------------------
require("scripts/globals/status");

local ELVAAN = 17621561

function onMobSpawn(mob)
    mob:setMod(MOD_REGEN, 0)
end;

function onMobDeath(mob, player, isKiller)
    local elvaan = GetMobByID(ELVAAN)
    if (elvaan ~= nil) then
        local pos = mob:getPos()
        elvaan:setSpawn(pos.x, pos.y, pos.z, pos.rot)
        elvaan:spawn()
        if (player ~= nil) then
            elvaan:updateEnmity(player)
        end
    end
end;
