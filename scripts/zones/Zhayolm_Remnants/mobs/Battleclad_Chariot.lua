-----------------------------------
-- Area: Zhayolm Remnants
--   NM: Battleclad Chariot
-----------------------------------

mixins = { require("scripts/mixins/families/chariot") }

require("scripts/globals/titles")
-----------------------------------
function onMobDeath(mob, player, isKiller)
    player:addTitle(STAR_CHARIOTEER)
end

