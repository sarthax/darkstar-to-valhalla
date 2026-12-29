-----------------------------------
-- Area: Nyzul Isle
--  Mob: Ziz
-----------------------------------
-- 2026-09-03: real Layout 8 "Birds" enemy pool -- part of the ELIMINATE_ALL_ENEMIES
-- objective, see IDs.lua's mob[51].ENEMY_LAYOUTS. Real, pre-existing mob_spawn_points/mob_groups
-- rows (zone 77) -- just never wired to anything before.
-----------------------------------
-- Night sleep: ZizMix via onMobSpawn/onMobEngaged (see families/ziz.lua).
-- Neck-sack / silence damage: cockatrice_ziz via mixins auto-apply (luautils applyMixins).
mixins = { require("scripts/mixins/families/cockatrice_ziz") }
require("scripts/mixins/families/ziz")
require("scripts/globals/nyzul")
-----------------------------------
function onMobSpawn(mob)
    ZizMix.onSpawn(mob)
end

function onMobEngaged(mob, target)
    ZizMix.onEngage(mob)
end

function onMobDeath(mob, player, isKiller)
    Nyzul.eliminateAllKill(mob)
    Nyzul.specifiedEnemyKill(mob)
end

