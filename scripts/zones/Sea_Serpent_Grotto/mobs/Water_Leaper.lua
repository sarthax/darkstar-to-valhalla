-----------------------------------
-- Area: Sea Serpent Grotto
--  Mob: Water Leaper
-- Ported from LSB ee1f794 (Methods Create Madness qm1)
-- Annals of Truth (WS trials) death hook retained from feat/quests-ws-1
-- SQL: pool 4311 cmbDmgMult 150 (exclusive)
-- Mob id 17498565 from sql/mob_spawn_points.sql
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/keyitems");
require("scripts/globals/ws_quest");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 60);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    wsQuest.onAnnalsNmDeath(mob, player);
end;
