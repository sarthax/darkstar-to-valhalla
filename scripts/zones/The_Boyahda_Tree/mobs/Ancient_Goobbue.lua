-----------------------------------
-- Area: The Boyahda Tree
--   NM: Ancient Goobbue
-- Ported from LSB ee1f794 scripts/zones/The_Boyahda_Tree/mobs/Ancient_Goobbue.lua
-- Immunities: DB-only in DSP (mob_pools.immunity); see sql/slices/nm-scripts-1/
-- Hundred Fists: custom loop (starts 98-99% HP, repeats every 65s) — not JobSpecialMix
-- Skipped: xi.hunts, addImmunity Lua, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 20000);
    mob:setMobMod(MOBMOD_GIL_MAX, 20000);
    -- LSB mixins/draw_in → MOBMOD_DRAW_IN (see Voluptuous_Vivian)
    mob:setMobMod(MOBMOD_DRAW_IN, 1);
    -- LSB immunities: TERROR, SILENCE, DARK_SLEEP, LIGHT_SLEEP, PETRIFY
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY (SQL mask cannot encode these)
    -- Applied via mob_pools.immunity = 17 (SLEEP=1 SILENCE=16 STUN=8 etc.)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_CRITHITRATE, 25);
    mob:setLocalVar("[2hour]HPP", math.random(98, 99));
    mob:setLocalVar("[2hour]Time", 0);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    -- LSB: Hundred Fists once below [2hour]HPP, then every 65s
    if (mob:getHPP() >= mob:getLocalVar("[2hour]HPP")) then
        return;
    end

    local currentTime = os.time();
    local twoHourTime = mob:getLocalVar("[2hour]Time");
    if (twoHourTime == 0) then
        mob:setLocalVar("[2hour]Time", currentTime);
        return;
    end

    if (currentTime < twoHourTime) then
        return;
    end

    mob:useMobAbility(690); -- hundred_fists
    mob:setLocalVar("[2hour]Time", currentTime + 65);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module in this tree; skipped.
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(75600, 86400)); -- LSB 75600-86400s
end;
