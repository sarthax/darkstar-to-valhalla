-----------------------------------
-- Area: Jade Sepulcher
--   NM: Phantom Puk
-- BCNM: Shadows of the Mind
-- Mirrors LandSandBoat scripts/zones/Jade_Sepulcher/mobs/Phantom_Puk.lua
-----------------------------------
require("scripts/globals/status");
-----------------------------------

local BOREAS_MANTLE = 1980;

function onMobInitialize(mob)
    mob:setMod(MOD_GRAVITYRES, 100);
    mob:setMod(MOD_SILENCERES, 100);
    mob:setMod(MOD_SLEEPRES, 100);
    mob:setMod(MOD_PETRIFYRES, 100);
    mob:setMod(MOD_WIND_ABSORB, 100);
end;

function onMobSpawn(mob)
    mob:setMod(MOD_ACC, 338);
end;

function onMobEngaged(mob, target)
    local mobId = mob:getID();
    if (mobId == 17051655 or mobId == 17051661 or mobId == 17051667) then
        mob:setLocalVar("boreas_mantle", os.time() + math.random(15, 45));
    end
end;

function onMobFight(mob, target)
    local mobId = mob:getID();
    if (mobId == 17051655 or mobId == 17051661 or mobId == 17051667) then
        local now = os.time();
        local nextUse = mob:getLocalVar("boreas_mantle");
        if (nextUse > 0 and nextUse <= now) then
            mob:useMobAbility(BOREAS_MANTLE);
            mob:setTP(0);
            mob:setLocalVar("boreas_mantle", now + math.random(60, 90));
        end
    end
end;

function onMobDeath(mob, player, isKiller)
    local mobId = mob:getID();
    if (mobId == 17051655 or mobId == 17051661 or mobId == 17051667) then
        for cloneId = mobId + 1, mobId + 4 do
            local clone = GetMobByID(cloneId);
            if (clone ~= nil and clone:isSpawned()) then
                DespawnMob(cloneId);
            end
        end
    end
end;
