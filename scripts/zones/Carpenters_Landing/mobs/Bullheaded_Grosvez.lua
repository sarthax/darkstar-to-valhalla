-----------------------------------
-- Area: Carpenters Landing
--   NM: Bullheaded Grosvez
-- Ported from LSB ee1f794 scripts/zones/Carpenters_Landing/mobs/Bullheaded_Grosvez.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP
    -- SQL immunity fill only if pool currently 0 (desired mask 1)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    -- LSB forces Hundred Fists as the special
    JobSpecialMix.config(mob, { specials = { { id = 690 } } }); -- hundred_fists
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

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
