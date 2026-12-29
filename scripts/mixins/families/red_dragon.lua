-----------------------------------
-- Red dragon family mixin (LSB ee1f794).
-- ToAU/WotG red dragons (Dahak, etc.): silence grants regain.
--
-- DSP adaptations:
--   - effect:getEffectType() -> effect:getType()
--   - xi.mod.REGAIN / xi.effect.SILENCE -> MOD_REGAIN / EFFECT_SILENCE
--   - TAKE_DAMAGE fire/water TP adjust omitted: DSP has no TAKE_DAMAGE listener
-----------------------------------

require("scripts/globals/mixins")
require("scripts/globals/status")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

g_mixins.families.red_dragon = function(redDragonMob)
    -- regain of 150 per tick while silence is on
    redDragonMob:addListener("EFFECT_GAIN", "RED_DRAGON_EFFECT_GAIN", function(mob, effect)
        if effect:getType() == EFFECT_SILENCE then
            mob:addMod(MOD_REGAIN, 150)
        end
    end)

    redDragonMob:addListener("EFFECT_LOSE", "RED_DRAGON_EFFECT_LOSE", function(mob, effect)
        if effect:getType() == EFFECT_SILENCE then
            mob:delMod(MOD_REGAIN, 150)
        end
    end)
end

return g_mixins.families.red_dragon
