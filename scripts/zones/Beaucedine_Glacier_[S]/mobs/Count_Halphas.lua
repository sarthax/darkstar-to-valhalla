-----------------------------------
-- Area: Beaucedine Glacier [S]
-- NM:   Count Halphas (17334540)
-- WotG19 Betrayal at Beaucedine
-- Spawn/adds: LSB Count_Halphas.lua; coords from beaucedine_glacier_s/mobs.yaml
-----------------------------------

require("scripts/globals/missions");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    local nmId = mob:getID();
    for mobId = nmId + 1, nmId + 4 do
        SpawnMob(mobId);
    end
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    local nmId = mob:getID();
    for mobId = nmId + 1, nmId + 4 do
        if (GetMobByID(mobId):isSpawned()) then
            DespawnMob(mobId);
        end
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    local nmId = mob:getID();
    for mobId = nmId + 1, nmId + 4 do
        if (GetMobByID(mobId):isSpawned()) then
            DespawnMob(mobId);
        end
    end

    if (player:getCurrentMission(WOTG) == BETRAYAL_AT_BEAUCEDINE and player:getVar("BetrayalAtBeaucedine") == 1) then
        player:setVar("BetrayalAtBeaucedine", 2);
    end
end;
