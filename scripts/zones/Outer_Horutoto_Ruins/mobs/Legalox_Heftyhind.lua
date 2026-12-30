-----------------------------------
-- Area: Outer Horutoto Ruins
--   NM: Legalox Heftyhind
-- Ported from LSB ee1f794
-- Skipped: xi.hunts; shared pool Aipaloovik (no cmbDmgMult edit)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMod(MOD_DOUBLE_ATTACK, 75);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:addStatusEffect(EFFECT_STONESKIN, 100, 0, 300);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    -- LSB: Slow AE (not always)
    if ((math.random(1, 100) >= 25) or (target:hasStatusEffect(EFFECT_SLOW) == true)) then
        return 0, 0, 0;
    end
    local duration = math.random(15, 25);
    target:addStatusEffect(EFFECT_SLOW, 15, 0, duration);
    return SUBEFFECT_DEFENSE_DOWN, msgBasic.ADD_EFFECT_STATUS, EFFECT_SLOW; -- no SUBEFFECT_SLOW in DSP status.lua
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
