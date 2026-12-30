-----------------------------------
-- Area: Uleguerand Range
--   NM: Father Frost
-- Ported from LSB ee1f794
-- Spike power 50 from LSB; onSpikesDamage via DSP Aqrabuamelu pattern
-- PH: Snow_Maiden 16797809 (mob_spawn_points); NM 16797810
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");

local FATHER_FROST = 16797810;
local SNOW_MAIDEN = 16797809;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_AUTO_SPIKES, mob:getShortID());
    mob:addStatusEffect(EFFECT_ICE_SPIKES, 50, 0, 0);
    mob:getStatusEffect(EFFECT_ICE_SPIKES):setFlag(32); -- EFFECTFLAG_DEATH
end;

-----------------------------------
-- onSpikesDamage
-----------------------------------

function onSpikesDamage(mob, target, damage)
    local INT_diff = mob:getStat(MOD_INT) - target:getStat(MOD_INT);
    if (INT_diff > 20) then
        INT_diff = 20 + ((INT_diff - 20) * 0.5);
    end
    local dmg = ((damage + INT_diff) * 0.5);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_ICE, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_ICE, 0);
    dmg = adjustForTarget(target, dmg, ELE_ICE);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_ICE, dmg);
    if (dmg < 0) then
        dmg = 0;
    end
    return SUBEFFECT_ICE_SPIKES, 44, dmg;
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    DisallowRespawn(FATHER_FROST, true);
    DisallowRespawn(SNOW_MAIDEN, false);
    GetMobByID(SNOW_MAIDEN):setRespawnTime(GetMobRespawnTime(SNOW_MAIDEN));
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
