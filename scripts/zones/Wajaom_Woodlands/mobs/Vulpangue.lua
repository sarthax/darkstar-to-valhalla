-----------------------------------
-- Area: Wajaom Woodlands
--  ZNM: Vulpangue
-- Ported from LSB ee1f794
-- Skipped: rage mixin; day-element FIRE_ABSORB (VanadielDayElement)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:addMod(MOD_WIND_ABSORB, 100);
    mob:setLocalVar("HPP", 90);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    local defUpHPP = mob:getLocalVar("HPP");
    if (mob:getHPP() <= defUpHPP) then
        if (mob:getHPP() > 10) then
            mob:addMod(MOD_ACC, 10);
            mob:addMod(MOD_ATT, 10);
            mob:setLocalVar("HPP", mob:getHPP() - 10);
        end
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
