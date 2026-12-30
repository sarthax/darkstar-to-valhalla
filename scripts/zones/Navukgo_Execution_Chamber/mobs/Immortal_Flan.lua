-----------------------------------
-- Area: Navukgo Execution Chamber
-- Mob: Immortal Flan (Omens BCNM 1122)
-- Ported from LSB ee1f794 Immortal_Flan.lua
-- Skipped: BASE_DAMAGE_MULTIPLIER (no MOBMOD in Valhalla status.lua)
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------
function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO,1);
    mob:setMobMod(MOBMOD_SIGHT_RANGE,15);
    mob:setMobMod(MOBMOD_MAGIC_COOL,35);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------
function onMobSpawn(mob)
    mob:SetMagicCastingEnabled(false);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------
function onMobEngaged(mob,target)
    mob:setMod(MOD_REGAIN,30);
    mob:SetMagicCastingEnabled(true); -- Doesn't buff before the fight starts
end;

-----------------------------------
-- onMobDeath
-----------------------------------
function onMobDeath(mob,player,isKiller)
end;
