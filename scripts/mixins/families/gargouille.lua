-----------------------------------
-- Gargouille family mixin (LSB ee1f794).
-- Switches standing <-> flying every 3–4 minutes.
-- Standing (AnimationSub 0): terror_eye / triumphant_roar / bloody_claw
-- Flying (AnimationSub 1): dark_mist / dark_orb; EVA +60, DMGMAGIC -12
--
-- DSP adaptations:
--   - COMBAT_TICK / ROAM_TICK -> TICK
--   - GetSystemTime -> os.time(); math.randomInt -> math.random
--   - LSB anim 4/5 remapped to 0/1 so existing Valhalla skill checks match
--     (dark_orb/dark_mist require anim 1; terror_eye/triumphant_roar require 0)
--   - LSB DMGMAGIC -1250 (/10000) -> -12 (/100)
-- Skill-list swaps omitted: anim-gated onMobSkillCheck already selects moves.
-----------------------------------

require("scripts/globals/mixins")
require("scripts/globals/status")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

local STANDING = 0
local FLYING = 1

local function changeStance(mob)
    if mob:AnimationSub() == STANDING then
        mob:AnimationSub(FLYING)
        mob:addMod(MOD_EVA, 60)
        mob:addMod(MOD_DMGMAGIC, -12)
    else
        mob:AnimationSub(STANDING)
        mob:delMod(MOD_EVA, 60)
        mob:delMod(MOD_DMGMAGIC, -12)
    end
    mob:setLocalVar("formTimer", os.time() + math.random(180, 240))
end

g_mixins.families.gargouille = function(gargouilleMob)
    gargouilleMob:addListener("SPAWN", "GARGOUILLE_SPAWN", function(mob)
        mob:AnimationSub(STANDING)
        mob:setLocalVar("formTimer", os.time() + math.random(180, 240))
    end)

    gargouilleMob:addListener("TICK", "GARGOUILLE_TICK", function(mob)
        if os.time() - mob:getLocalVar("formTimer") >= 0 then
            changeStance(mob)
        end
    end)
end

return g_mixins.families.gargouille
