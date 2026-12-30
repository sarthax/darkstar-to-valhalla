-----------------------------------
-- Area: Navukgo Execution Chamber
-- Mob: Immortal Flan (Omens BCNM 1122)
-- Ported from LSB ee1f794 Immortal_Flan.lua (no pool-row edits)
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------
function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO,1);
    mob:setMobMod(MOBMOD_MAGIC_COOL,35);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------
function onMobSpawn(mob)
end;

-----------------------------------
-- onMobDeath
-----------------------------------
function onMobDeath(mob,player,isKiller)
end;
