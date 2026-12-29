-----------------------------------
-- Area: Ro'Maeve
--   NM: Lode Golem
-- Ported from LSB ee1f794 (Shantotto Ascension M8 fragment; fragment via mission)
-- LSB UDMG* -10000 → DSP -100. Skipped: FIRE/WIND/THUNDER/LIGHT_SDT (no MOD_*_SDT)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- JP wiki: only takes ice, earth, water and dark magic.
    mob:setMod(MOD_UDMGPHYS, -100);
    mob:setMod(MOD_UDMGRANGE, -100);
    mob:setMod(MOD_UDMGBREATH, -100);
    -- SDT element gates not ported (unsupported mods)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
