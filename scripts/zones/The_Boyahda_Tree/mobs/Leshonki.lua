-----------------------------------
-- Area: The Boyahda Tree
--   NM: Leshonki
-- Ported from LSB ee1f794 scripts/zones/The_Boyahda_Tree/mobs/Leshonki.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default
--   and only when the pool is not shared by differently-named mobs in other zones.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose, unsupported RES_RANK
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/weather");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 6000);
    mob:setMobMod(MOBMOD_GIL_MAX, 6000);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- LSB BASE_DAMAGE_MULTIPLIER 150 -> cmbDmgMult SQL if default 100 and pool safe
end;

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    local hour = VanadielHour();
    if (hour >= 6 and hour < 18) then
        mob:setMod(MOD_REGEN, 160);
    else
        mob:setMod(MOD_REGEN, 0);
    end
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    local hour = VanadielHour();
    if (hour >= 6 and hour < 18) then
        mob:setMod(MOD_REGEN, 160);
    else
        mob:setMod(MOD_REGEN, 0);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
