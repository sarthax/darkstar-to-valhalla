-----------------------------------
-- Area: Garlaige Citadel
--   NM: Chandelier
-- Ported from LSB ee1f794: no-drops self-destruct when engaged with no enmity.
-- cmbDmgMult 400 in sql/mob_pools.sql (pool 692).
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 120);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    local ce = mob:getCE(target);
    local ve = mob:getVE(target);
    if (ce == 0 and ve == 0) then
        mob:setMobMod(MOBMOD_NO_DROPS, 1);
        mob:useMobAbility(511); -- self-destruct
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
