-----------------------------------
-- Area: Outer Horutoto Ruins
--  MOB: Jack of Batons
-----------------------------------

require("scripts/globals/titles");
require("scripts/globals/missions");

local JACKS = {17572197, 17572198, 17572199, 17572200};

local function allJacksDown(excludeId)
    for _, id in ipairs(JACKS) do
        if (id ~= excludeId) then
            local action = GetMobAction(id);
            if not (action == 0 or (action >= 21 and action <= 23)) then
                return false;
            end
        end
    end
    return true;
end

-----------------------------------
-- onMobSpawn Action
-----------------------------------

function onMobSpawn(mob)
    mob:setLocalVar("popTime", os.time())
end;

-----------------------------------
-- onMobRoam Action
-----------------------------------

function onMobRoam(mob)
    local spawnTime = mob:getLocalVar("popTime");

    if (os.time() - spawnTime > 180) then
        DespawnMob(mob:getID());
    end

end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    local CurrentMission = player:getCurrentMission(WINDURST);
    local MissionStatus = player:getVar("MissionStatus");

    -- Full Moon Fountain: wait until all four Jacks are down (LSB 6_1_Full_Moon_Fountain)
    if (CurrentMission == FULL_MOON_FOUNTAIN and MissionStatus == 1 and allJacksDown(mob:getID())) then
        player:setVar("MissionStatus",2);
    end
end;
