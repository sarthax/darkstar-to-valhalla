-----------------------------------
-- Area: Yuhtunga Jungle
--   NM: Mischievous Micholas
-- Ported from LSB ee1f794. Pool 2677 shared with Nyzul — no pool UPDATE;
-- immunities / damage via script setMobMod / setMod only.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities SLEEP+SILENCE (=17); apply per-instance (shared pool)
    mob:setMobMod(MOBMOD_IMMUNITY, 17);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- LSB BASE_DAMAGE_MULTIPLIER 150 — no DSP mobmod; approximate with ATT
    mob:addMod(MOD_ATT, 50);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
