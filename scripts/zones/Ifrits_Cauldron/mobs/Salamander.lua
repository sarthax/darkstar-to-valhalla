-----------------------------------
-- Area: Ifrit's Cauldron
--  MOB: Salamander
-- Bastok Mission 6-2 (Pirate's Cove)
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onMobSpawn Action
-----------------------------------

function onMobSpawn(mob)
    -- LSB Salamander: idle despawn after 180s if unclaimed
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
