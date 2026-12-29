-----------------------------------
-- Area: The Ashu Talif (The Black Coffin)
--  MOB: Ashu Talif Crew
-----------------------------------

require("scripts/globals/status");
local TheAshuTalif = require("scripts/zones/The_Ashu_Talif/IDs");

-----------------------------------
-- onMobSpawn Action
-----------------------------------

function onMobSpawn(mob)
end;

-----------------------------------
-- onMobEngaged Action
-----------------------------------

function onMobEngaged(mob,target)
    local _inst = mob:getInstance()
    if (_inst == nil) then
        return
    end
    local allies = _inst:getAllies();
    for i,v in pairs(allies) do
        if (v:isAlive()) then
            v:setLocalVar("ready",1);
        end
    end

    local _inst = mob:getInstance()
    if (_inst == nil) then
        return
    end
    local mobs = _inst:getMobs();
    for i,v in pairs(mobs) do
        if(v:isAlive()) then
            v:setLocalVar("ready",1);
        end
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    local instance = mob:getInstance();
    if (instance == nil) then
        return
    end
    instance:setProgress(instance:getProgress() + 1);
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
end;
