-----------------------------------
-- Area: La Vaule [S]
-- NM:   Galarhigg (17125681 / 17125682 / 17125683)
-- WotG07 Purple, The New Black
-- IDs: sql/mob_spawn_points.sql; behavior from LSB Galarhigg.lua
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- Win handled by BCNM battlefield condition (bcnm_battlefield 2721)
end;
