-----------------------------------
-- Area: Ro'Maeve
--   NM: Steely Weapon
-- Ported from LSB ee1f794 (Shantotto Ascension M8 fragment; fragment via mission)
-- LSB UDMG* -10000 (/10000 scale) → DSP MOD_UDMG* -100
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- JP wiki: only takes damage from ranged attacks.
    mob:setMod(MOD_UDMGPHYS, -100);
    mob:setMod(MOD_UDMGMAGIC, -100);
    mob:setMod(MOD_UDMGBREATH, -100);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
