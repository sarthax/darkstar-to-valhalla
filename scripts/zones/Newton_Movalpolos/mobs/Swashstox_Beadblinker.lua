-----------------------------------
-- Area: Newton Movalpolos
--   NM: Swashstox Beadblinker
-- Ported from LSB ee1f794: spawn/assist/despawn two Moblin guards (+1,+2)
-----------------------------------
require("scripts/globals/status");

function onMobSpawn(mob)
    local mobId = mob:getID();
    for i = 1, 2 do
        local guardID = mobId + i;
        local pos = mob:getPos();
        SpawnMob(guardID);
        local guard = GetMobByID(guardID);
        if (guard ~= nil) then
            guard:setSpawn(pos.x + i, pos.y - 0.5, pos.z - i, pos.rot);
        end
    end
end;

function onMobFight(mob, target)
    local mobId = mob:getID();
    for i = 1, 2 do
        local guard = GetMobByID(mobId + i);
        if (guard ~= nil and guard:isAlive()) then
            guard:updateEnmity(target);
        end
    end
end;

function onMobDeath(mob, player, isKiller)
    local mobId = mob:getID();
    for i = 1, 2 do
        DespawnMob(mobId + i);
    end
end;

function onMobDespawn(mob)
    local mobId = mob:getID();
    for i = 1, 2 do
        DespawnMob(mobId + i);
    end
end;
