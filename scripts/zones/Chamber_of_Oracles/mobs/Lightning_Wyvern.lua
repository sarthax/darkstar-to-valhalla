-----------------------------------
-- Area: Chamber of Oracles
--  Mob: Lightning Wyvern
-- KSNM: Eye of the Storm
-- Ported from LSB ee1f794
-- Skipped: RES_RANK, BASE_DAMAGE_MULTIPLIER
-- Wind Wall ability id 815 (sql/mob_skills.sql)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_REGAIN, 100);
    mob:setMobMod(MOBMOD_SIGHT_RANGE, 17);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    mob:useMobAbility(815); -- Wind Wall
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
