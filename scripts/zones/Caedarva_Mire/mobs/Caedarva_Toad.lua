-----------------------------------
-- Area: Caedarva Mire
--  Mob: Caedarva Toad
-- Quest: The Wayward Automation
-- Ported from LSB ee1f794
-- Skipped: RES_RANK, BASE_DAMAGE_MULTIPLIER, weapon-skill cmb timer, quest CharVar (DSP quest not wired)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_REGAIN, 100);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
