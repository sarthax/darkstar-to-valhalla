-----------------------------------
-- Cockatrice family mixin (LSB ee1f794).
-- Neck-sack AnimationSub after TP moves:
--   sound_vacuum (408) -> anim 2 (inflated)
--   sound_blast (410)  -> anim 0 (deflated)
--   other skills       -> anim 1
--
-- DSP adaptations:
--   - WEAPONSKILL_STATE_EXIT only passes (mob, skillId); no wasExecuted flag
--   - setAnimationSub -> AnimationSub()
-- Skill-choose helpers (xi.mix.cockatrice.onMobMobskillChoose) omitted: DSP has no
-- onMobMobskillChoose hook; lists already contain the moves.
-----------------------------------

require("scripts/globals/mixins")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

local SOUND_VACUUM = 408
local SOUND_BLAST  = 410

g_mixins.families.cockatrice = function(cockatriceMob)
    cockatriceMob:addListener("WEAPONSKILL_STATE_EXIT", "COCKATRICE_ABILITY", function(mobArg, skillId)
        if skillId == nil then
            return
        end
        if skillId == SOUND_VACUUM then
            mobArg:AnimationSub(2)
        elseif skillId == SOUND_BLAST then
            mobArg:AnimationSub(0)
        else
            mobArg:AnimationSub(1)
        end
    end)
end

return g_mixins.families.cockatrice
