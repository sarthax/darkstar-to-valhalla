-----------------------------------
-- Area: Dynamis Xarcabard
--  NM:  Ying
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onMobInitialize Action
-----------------------------------

function onMobInitialize(mob,target)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    local dynaLord = GetMobByID(17330177);
    if (dynaLord ~= nil and dynaLord:getLocalVar("magImmune") < 2) then -- both dragons have not been killed initially
        dynaLord:addMod(MOD_UDMGMAGIC, 100);
        dynaLord:addMod(MOD_UDMGBREATH, 100);
        dynaLord:setLocalVar("magImmune", 0);
        mob:setSpawn(-364,-35.661,17.254); -- Reset Ying's spawn point to initial spot.
    else
        mob:setSpawn(-414.282,-44,20.427); -- Spawned by DL, reset to DL's spawn point.
    end
end;

-----------------------------------
-- onMobFight Action
-----------------------------------

function onMobFight(mob,target)
    local YangID = 17330184;
    local YangToD = mob:getLocalVar("YangToD");
    -- Repop Yang every 30 seconds if Ying is up and Yang is not.
    if (GetMobAction(YangID) == ACTION_NONE and os.time() > YangToD+30) then
        local yang = GetMobByID(YangID);
        if (yang ~= nil) then
            yang:setSpawn(mob:getXPos(), mob:getYPos(), mob:getZPos());
        end
        local spawned = SpawnMob(YangID);
        if (spawned ~= nil) then
            spawned:updateEnmity(target);
        end
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    local Yang = GetMobByID(17330184);
    local dynaLord = GetMobByID(17330177);
    -- localVars clear on death, so setting it on its partner
    if (Yang ~= nil) then
        Yang:setLocalVar("YingToD", os.time());
    end
    if (dynaLord ~= nil and dynaLord:getLocalVar("magImmune") == 0) then
        dynaLord:delMod(MOD_UDMGMAGIC, 100);
        dynaLord:delMod(MOD_UDMGBREATH, 100);
        if (dynaLord:getLocalVar("physImmune") == 1) then -- other dragon is also dead
            dynaLord:setLocalVar("physImmune", 2);
            dynaLord:setLocalVar("magImmune", 2);
        else
            dynaLord:setLocalVar("magImmune", 1);
        end
    end
end;