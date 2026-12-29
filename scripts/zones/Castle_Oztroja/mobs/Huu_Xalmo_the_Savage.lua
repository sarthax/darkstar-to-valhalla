-----------------------------------
-- Area: Castle Oztroja
--   NM: Huu Xalmo the Savage
-- Ported from LSB ee1f794 scripts/zones/Castle_Oztroja/mobs/Huu_Xalmo_the_Savage.lua
-- Immunities: DB-only in DSP (mob_pools.immunity); see sql/slices/nm-scripts-1/
-- Skipped: xi.hunts, addImmunity Lua, unsupported RES_RANK / SONG_SPELLCASTING_TIME mods
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    -- LSB immunities: LIGHT_SLEEP
    -- Applied via mob_pools.immunity = 1 (SLEEP=1 SILENCE=16 STUN=8 etc.)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    -- TODO(DSP): LSB RES_RANK mods (STUN/SLEEP/SILENCE) — no MOD_*_RES_RANK in status.lua
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    JobSpecialMix.onEngage(mob);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    JobSpecialMix.onFight(mob, target);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module in this tree; skipped.
end;
