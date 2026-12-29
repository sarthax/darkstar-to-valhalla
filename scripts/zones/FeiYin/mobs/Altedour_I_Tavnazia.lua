-----------------------------------
-- Area: FeiYin
--   NM: Altedour I Tavnazia
-- Ported from LSB ee1f794 scripts/zones/FeiYin/mobs/Altedour_I_Tavnazia.lua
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
    -- LSB immunities: SILENCE, STUN
    -- SQL immunity fill only if pool currently 0 (desired mask 24)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMod(MOD_UDMGMAGIC, -5000);
    mob:setMod(MOD_STORETP, 140);
    -- LSB BASE_DAMAGE_MULTIPLIER 250 -> cmbDmgMult SQL if default 100
    -- TODO(DSP): LSB *_RES_RANK mods — no MOD_*_RES_RANK in status.lua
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
