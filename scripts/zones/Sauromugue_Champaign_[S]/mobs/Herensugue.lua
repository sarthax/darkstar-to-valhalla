-----------------------------------
-- Area: Sauromugue Champaign [S]
--   NM: Herensugue
-- Ported from LSB ee1f794 scripts/zones/Sauromugue_Champaign_[S]/mobs/Herensugue.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default
--   and only when the pool is not shared by differently-named mobs in other zones.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose, unsupported RES_RANK
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_TRIPLE_ATTACK, 90);
    mob:addMod(MOD_REGAIN, 75);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(7200, 14400)); -- LSB 7200-14400s
end;
