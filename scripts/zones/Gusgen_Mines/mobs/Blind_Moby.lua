-----------------------------------
-- Area: Gusgen Mines
--  MOB: Blind Moby
-- Bastok Mission 3-2 (To the Forsaken Mines)
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onMobSpawn Action
-----------------------------------

function onMobSpawn(mob)
    -- LSB Blind_Moby: idle despawn after 300s if unclaimed
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
