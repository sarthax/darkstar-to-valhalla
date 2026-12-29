-----------------------------------
-- Area: Periqia
--  Mob: Draugar's Wyvern
-- Involved in Assault: Requiem
-----------------------------------
-- Ported from LSB ee1f794 scripts/zones/Periqia/mobs/Draugars_Wyvern.lua.
-- Spawn rows already exist as Draugars_Wyvern (e.g. 17006618); script was missing.
-- DSP has no xi.assault.adjustMobLevel — level comes from mob_groups / instance cap.
-----------------------------------
require("scripts/globals/status")
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_HPP, -10)
    mob:setMod(MOD_ATTP, 15)
    mob:setMod(MOD_DMGBREATH, -5000)
    mob:addMod(MOD_SLEEPRES, 100)
end

function onMobDeath(mob, player, isKiller)
end
