-----------------------------------
-- Ruszor family mixin (LSB ee1f794).
-- While stoneskin is up, AnimationSub 1 absorbs ice and 2 absorbs water.
-- DSP adaptations: COMBAT_TICK -> TICK; AnimationSub() get/set.
-----------------------------------

require("scripts/globals/mixins")
require("scripts/globals/status")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

g_mixins.families.ruszor = function(ruszorMob)
    ruszorMob:addListener("TICK", "RUSZOR_AURA", function(mob)
        local animationSub = mob:AnimationSub()
        local hasEffect = mob:hasStatusEffect(EFFECT_STONESKIN)

        if animationSub == 1 and hasEffect then
            if mob:getMod(MOD_ICE_ABSORB) == 0 then
                mob:setMod(MOD_WATER_ABSORB, 0)
                mob:setMod(MOD_ICE_ABSORB, 100)
            end
        elseif animationSub == 2 and hasEffect then
            if mob:getMod(MOD_WATER_ABSORB) == 0 then
                mob:setMod(MOD_ICE_ABSORB, 0)
                mob:setMod(MOD_WATER_ABSORB, 100)
            end
        elseif animationSub ~= 0 and not hasEffect then
            mob:AnimationSub(0)
            mob:setMod(MOD_ICE_ABSORB, 0)
            mob:setMod(MOD_WATER_ABSORB, 0)
        end
    end)
end

return g_mixins.families.ruszor
