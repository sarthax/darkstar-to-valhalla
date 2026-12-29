-----------------------------------
-- Area: Mamook
--   NM: Zizzy Zillah
-----------------------------------

mixins = { require("scripts/mixins/families/cockatrice_ziz") }

-----------------------------------
-- onMobSpawn
-----------------------------------
function onMobSpawn(mob)
    mob:AnimationSub(1)
end

-----------------------------------
-- onMobDeath
-----------------------------------
function onMobDeath(mob, player, isKiller)
end
