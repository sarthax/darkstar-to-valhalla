-----------------------------------
-- Lycopodium family mixin (LSB ee1f794).
-- Passive until damaged (or as ally): no auto-attack / no mob abilities.
-- Engages briefly (~45s) then disengages if never damaged and still full HP.
--
-- DSP adaptations:
--   - COMBAT_TICK / ROAM_TICK -> TICK
--   - TAKE_DAMAGE -> ATTACKED (DSP has no TAKE_DAMAGE listener)
--   - setAutoAttackEnabled / setMobAbilityEnabled -> SetAutoAttackEnabled /
--     SetMobAbilityEnabled
-----------------------------------

require("scripts/globals/mixins")
require("scripts/globals/status")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

g_mixins.families.lycopodium = function(mob)
    mob:addListener("SPAWN", "LYCOPODIUM_SPAWN", function(lycopodium)
        lycopodium:SetAutoAttackEnabled(false)
        lycopodium:SetMobAbilityEnabled(false)
        lycopodium:setMobMod(MOBMOD_ALWAYS_AGGRO, 1)
    end)

    mob:addListener("DISENGAGE", "LYCOPODIUM_DISENGAGE", function(lycopodium)
        if not lycopodium:isAlly() then
            lycopodium:SetAutoAttackEnabled(false)
            lycopodium:SetMobAbilityEnabled(false)
        end
    end)

    mob:addListener("ENGAGE", "LYCOPODIUM_ENGAGE", function(lycopodium)
        lycopodium:setLocalVar("[lycopodium]disengageTime", lycopodium:getBattleTime() + 45)
        if lycopodium:isAlly() then
            lycopodium:SetAutoAttackEnabled(true)
            lycopodium:SetMobAbilityEnabled(true)
        end
    end)

    mob:addListener("TICK", "LYCOPODIUM_TICK", function(lycopodium)
        if lycopodium:isAlly() then
            lycopodium:SetAutoAttackEnabled(true)
            lycopodium:SetMobAbilityEnabled(true)
            return
        end

        -- Passive again while roaming at full HP and never damaged this life.
        if not lycopodium:isEngaged() and lycopodium:getHPP() == 100 then
            lycopodium:setLocalVar("[lycopodium]damaged", 0)
            lycopodium:SetAutoAttackEnabled(false)
            lycopodium:SetMobAbilityEnabled(false)
            return
        end

        local disengageTime = lycopodium:getLocalVar("[lycopodium]disengageTime")
        local damaged = lycopodium:getLocalVar("[lycopodium]damaged")

        if lycopodium:getHP() < lycopodium:getMaxHP() then
            lycopodium:SetAutoAttackEnabled(true)
            lycopodium:SetMobAbilityEnabled(true)
        elseif (
            disengageTime > 0
            and lycopodium:getBattleTime() > disengageTime
            and damaged == 0
        ) then
            lycopodium:setLocalVar("[lycopodium]disengageTime", 0)
            lycopodium:disengage()
        end
    end)

    mob:addListener("ATTACKED", "LYCOPODIUM_ATTACKED", function(lycopodium)
        lycopodium:SetAutoAttackEnabled(true)
        lycopodium:SetMobAbilityEnabled(true)
        if not lycopodium:isAlly() then
            lycopodium:setLocalVar("[lycopodium]damaged", 1)
        end
    end)
end

return g_mixins.families.lycopodium
