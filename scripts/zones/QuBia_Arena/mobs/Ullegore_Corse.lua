-----------------------------------
-- Area: Qu'Bia Arena
--  NM:  Ullegore (Corse form) -- Mumor's Encore phase 1
-- Death hands over to the Elvaan form (17621561) with shared hate.
-----------------------------------
require("scripts/globals/status");
require("scripts/zones/QuBia_Arena/TextIDs");

local ELVAAN = 17621561

function onMobSpawn(mob)
    mob:setMod(MOD_REGEN, 0)
    mob:setMobMod(MOBMOD_HP_STANDBACK, 0) -- black mage job would hold position; retail closes in and melees
    mob:setLocalVar("greeted", 0)
    mob:setLocalVar("laughed", 0)
end;

function onMobEngaged(mob, target)
    if (mob:getLocalVar("greeted") == 0) then
        mob:setLocalVar("greeted", 1)
        mob:messageText(mob, ENCORE_ULL_MORE_FUN, true)
    end
end;

function onMobDeath(mob, player, isKiller)
    if (mob:getLocalVar("laughed") == 0) then -- called once per party member
        mob:setLocalVar("laughed", 1)
        mob:messageText(mob, ENCORE_ULL_BWAHAHA, true)
    end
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
