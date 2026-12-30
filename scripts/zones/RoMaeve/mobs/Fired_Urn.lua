-----------------------------------
-- Area: Ro'Maeve
--  Mob: Fired Urn
-- Ported from LSB ee1f794
-- Only takes slashing (LSB SDT immunities -> DSP *RES 0 / UDMG 0)
-- ASA fragment handled by mission script
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_PIERCERES, 0);
    mob:setMod(MOD_IMPACTRES, 0);
    mob:setMod(MOD_HTHRES, 0);
    mob:setMod(MOD_UDMGMAGIC, 0);
    mob:setMod(MOD_UDMGBREATH, 0);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
