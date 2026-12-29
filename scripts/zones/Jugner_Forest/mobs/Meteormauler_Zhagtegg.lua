-----------------------------------
-- Area: Jugner Forest
--   NM: Meteormauler Zhagtegg
-- Ported from LSB ee1f794 scripts/zones/Jugner_Forest/mobs/Meteormauler_Zhagtegg.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- TODO(DSP): LSB rotz_bodyguarded_nm mixin not ported
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMod(MOD_UDMGMAGIC, -5000);
    mob:setMod(MOD_UDMGBREATH, -5000);
    mob:setMod(MOD_UDMGRANGE, -5000);
    mob:setMod(MOD_UDMGPHYS, -5000);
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
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
