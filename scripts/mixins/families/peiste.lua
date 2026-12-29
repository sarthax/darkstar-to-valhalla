-----------------------------------
-- Peiste family mixin (LSB ee1f794).
-- After grim_glower (2156), eyes glow (AnimationSub 1) and a gaze aura
-- applies petrification to enmity targets in range until anim clears.
-- Blindness clears the glow immediately.
--
-- DSP adaptations:
--   - COMBAT_TICK -> TICK
--   - WEAPONSKILL_USE passes (mob, target, skillId) only
--   - getEnmityList() returns a flat entity array (not {entity=...})
--   - setAnimationSub -> AnimationSub(); MobGazeMove
-----------------------------------

require("scripts/globals/mixins")
require("scripts/globals/status")
require("scripts/globals/monstertpmoves")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

local GRIM_GLOWER = 2156

g_mixins.families.peiste = function(peisteMob)
    peisteMob:addListener("WEAPONSKILL_USE", "PEISTE_MIXIN_WS_USE", function(mob, target, skillId)
        if skillId == GRIM_GLOWER and not mob:hasStatusEffect(EFFECT_BLINDNESS) then
            mob:AnimationSub(1)
            mob:timer(math.random(30, 45) * 1000, function(mobArg)
                if mobArg:AnimationSub() == 1 then
                    mobArg:AnimationSub(0)
                end
            end)
        end
    end)

    peisteMob:addListener("TICK", "PEISTE_MIXIN_TICK", function(mob)
        if mob:AnimationSub() ~= 1 then
            return
        end

        if mob:hasStatusEffect(EFFECT_BLINDNESS) then
            mob:AnimationSub(0)
            return
        end

        local enmityList = mob:getEnmityList()
        if enmityList == nil then
            return
        end

        for _, entity in pairs(enmityList) do
            if entity ~= nil and mob:checkDistance(entity) < 10 then
                if not entity:hasStatusEffect(EFFECT_PETRIFICATION) then
                    MobGazeMove(mob, entity, EFFECT_PETRIFICATION, 1, 0, 15)
                end
            end
        end
    end)
end

return g_mixins.families.peiste
