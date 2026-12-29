-----------------------------------
-- Tonberry family mixin (LSB ee1f794).
-- On death, increments EVERYONES_GRUDGE_KILLS for alliance members in zone (cap 480).
--
-- DSP adaptations:
--   - getCharVar/setCharVar -> getVar/setVar
-- Only wire to tonberry scripts that do NOT already bump the var inline.
-----------------------------------

require("scripts/globals/mixins")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

g_mixins.families.tonberry = function(tonberryMob)
    tonberryMob:addListener("DEATH", "TONBERRY_DEATH", function(mob, player)
        if not player then
            return
        end
        local alliance = player:getAlliance()
        for _, member in pairs(alliance) do
            if member:getZoneID() == player:getZoneID() then
                local kills = member:getVar("EVERYONES_GRUDGE_KILLS")
                if kills < 480 then
                    member:setVar("EVERYONES_GRUDGE_KILLS", kills + 1)
                end
            end
        end
    end)
end

return g_mixins.families.tonberry
