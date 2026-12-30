-----------------------------------
-- Area: Riverne - Site B01
--   NM: Spell Spitter Spilospok
-- Ported from LSB ee1f794
-- WAR; quest Go! Go! Gobmuffin!
-- Skipped: modern stun-hold, EFFECT_LOSE listener, roam face-portal pathing
-- SUPERLINK id 16896152 (Spell_Spitter_Spilospok mobid from mob_spawn_points)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_SOUND_RANGE, 20);
    mob:setMobMod(MOBMOD_SUPERLINK, 16896152);
    mob:setMod(MOD_REFRESH, 5);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
