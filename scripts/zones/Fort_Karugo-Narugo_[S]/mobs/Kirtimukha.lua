-----------------------------------
-- Area: Fort Karugo-Narugo [S]
--   NM: Kirtimukha
-- Ported from LSB ee1f794: Death Jacket pet via sql/mob_pets.sql (17170499, offset 1)
-- Pet spawn id 17170500 (Death_Jacket)
-----------------------------------
require("scripts/globals/status");

function onMobEngaged(mob, target)
    if (mob:getPet() == nil) then
        mob:spawnPet();
    end
end;

function onMobDeath(mob, player, isKiller)
    DespawnMob(17170500);
end;
