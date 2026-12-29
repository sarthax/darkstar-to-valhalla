-----------------------------------
-- Area: Zhayolm Remnants
--  Mob: Ziz
-----------------------------------
-- 2026-09-04: real trash mob (name confirmed exact-match against Topaz's own sql/mob_spawn_points.sql).
-- Calls the real temp-chest drop mechanic (scripts/globals/salvage.lua's spawnTempChest), same
-- pattern as Bhaflau/Silver Sea Remnants' own trash mobs.
-----------------------------------
mixins = { require("scripts/mixins/families/cockatrice_ziz") }
require("scripts/mixins/families/ziz")
require("scripts/globals/salvage")
local util = require("scripts/zones/Zhayolm_Remnants/zhayolm_util")
-----------------------------------
function onMobSpawn(mob)
    ZizMix.onSpawn(mob)
end

function onMobEngaged(mob, target)
    ZizMix.onEngage(mob)
end

function onMobDeath(mob, player, isKiller)
    -- fires once per alliance member; only the killer (or the no-owner call) drives progression
    if isKiller or not player then
        if not util.onMobDeath(mob) then
            salvageUtil.spawnTempChest(mob)
        end
    end
end

