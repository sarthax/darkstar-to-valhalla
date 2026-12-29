-----------------------------------
-- Area: Talacca Cove
--   NM: Imp Bandsman
-- BCNM: Call to Arms
-- Mirrors LandSandBoat scripts/zones/Talacca_Cove/mobs/Imp_Bandsman.lua
-----------------------------------
require("scripts/globals/status");
-----------------------------------

local BUGLE_CALL = 1712;

function onMobInitialize(mob)
    mob:setMod(MOD_POISONRES, 100);
    mob:setMod(MOD_SILENCERES, 100);
    mob:setMod(MOD_SLEEPRES, 100);
    mob:setMod(MOD_LULLABYRES, 100);
    mob:setMod(MOD_GRAVITYRES, 100);
    mob:setMod(MOD_SLOWRES, 100);
    mob:setMod(MOD_PARALYZERES, 100);
    mob:setMobMod(MOBMOD_SIGHT_RANGE, 25);
end;

function onMobSpawn(mob)
    mob:setMod(MOD_ATTP, 50);
    mob:setMod(MOD_STORETP, 110);
end;

function onMobWeaponSkill(target, mob, skill)
    if (skill:getID() ~= BUGLE_CALL) then
        return;
    end

    local impId = mob:getID();
    if (impId ~= 17010695 and impId ~= 17010701 and impId ~= 17010707) then
        return;
    end

    local currentTarget = mob:getTarget();
    mob:timer(3000, function(mobArg)
        local available = {};
        for cloneID = impId + 1, impId + 4 do
            local clone = GetMobByID(cloneID);
            if (clone ~= nil and not clone:isSpawned()) then
                table.insert(available, clone);
            end
        end
        if (#available > 0) then
            local add = available[math.random(1, #available)];
            SpawnMob(add:getID());
            add:setPos(mobArg:getXPos(), mobArg:getYPos(), mobArg:getZPos());
            if (currentTarget ~= nil) then
                add:updateEnmity(currentTarget);
            end
        end
    end);
end;

function onMobDeath(mob, player, isKiller)
    local impId = mob:getID();
    if (impId == 17010695 or impId == 17010701 or impId == 17010707) then
        for cloneID = impId + 1, impId + 4 do
            local clone = GetMobByID(cloneID);
            if (clone ~= nil and clone:isSpawned()) then
                DespawnMob(cloneID);
            end
        end
    end
end;
