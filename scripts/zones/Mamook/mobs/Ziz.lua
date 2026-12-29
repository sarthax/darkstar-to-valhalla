-----------------------------------
-- Area: Mamook
--  Mob: Ziz
-- Note: PH for Zizzy Zillah
-----------------------------------

mixins = { require("scripts/mixins/families/cockatrice_ziz") }
require("scripts/mixins/families/ziz")

-----------------------------------
-- onMobSpawn
-----------------------------------
function onMobSpawn(mob)
    ZizMix.onSpawn(mob)
end

-----------------------------------
-- onMobEngaged
-----------------------------------
function onMobEngaged(mob, target)
    ZizMix.onEngage(mob)
end

-----------------------------------
-- onMobDeath
-----------------------------------
function onMobDeath(mob, player, isKiller)
end
