-----------------------------------
-- Chariot family mixin (LSB ee1f794).
-- Chariots do not turn to face their target (classic NO_TURN behaviour).
--
-- DSP adaptations:
--   - setBehavior/getBehavior/xi.behavior -> setBehaviour/getBehaviour/BEHAVIOUR_*
--   - COMBAT_TICK face-target loop omitted: LSB itself marks face() as TODO (no LookAtTarget
--     Lua binding); NO_TURN is the real behaviour this mixin delivers.
-----------------------------------

require("scripts/globals/mixins")
require("scripts/globals/status")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

g_mixins.families.chariot = function(chariotMob)
    chariotMob:addListener("SPAWN", "CHARIOT_SPAWN", function(mob)
        mob:setBehaviour(bit.bor(mob:getBehaviour(), BEHAVIOUR_NO_TURN))
    end)
end

return g_mixins.families.chariot
