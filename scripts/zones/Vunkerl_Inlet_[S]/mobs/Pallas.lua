-----------------------------------
-- Area: Vunkerl Inlet [S]
--    NM: Pallas
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobSpawn(mob)
    mob:setLocalVar("petTimer", 0);
end;

function onMobFight(mob, target)
    -- calls one of three tigers, at most once a minute
    if (mob:getLocalVar("petTimer") > os.time()) then
        return;
    end
    for id = mob:getID() + 1, mob:getID() + 3 do
        local pet = GetMobByID(id);
        if (pet ~= nil and not pet:isSpawned()) then
            pet:setSpawn(mob:getXPos() + 1, mob:getYPos(), mob:getZPos() + 1);
            SpawnMob(id):updateEnmity(target);
            mob:setLocalVar("petTimer", os.time() + 60);
            return;
        end
    end
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    for id = mob:getID() + 1, mob:getID() + 3 do
        DespawnMob(id);
    end
    wotgLotteryNmDespawn(mob);
end;
