-----------------------------------
-- Cockatrice (Ziz) family mixin (LSB ee1f794 cockatrice_ziz).
-- Neck-sack AnimationSub after TP moves (same as cockatrice):
--   sound_vacuum (408) -> anim 2 (inflated)
--   sound_blast (410)  -> anim 0 (deflated)
--   other skills       -> anim 1
-- While silenced: MOBMOD_WEAPON_BONUS 150 (150% weapon damage).
--
-- DSP adaptations:
--   - WEAPONSKILL_STATE_EXIT only passes (mob, skillId); no wasExecuted flag
--   - setAnimationSub -> AnimationSub()
--   - LSB MOBMOD_BASE_DAMAGE_MULTIPLIER 150/100 -> MOBMOD_WEAPON_BONUS 150/0
--     (Valhalla: damage *= bonus/100 when bonus != 0; 0 = no multiplier)
--   - effect:getEffectType() -> effect:getType()
-- Skill-choose helpers omitted: DSP has no onMobMobskillChoose hook.
-----------------------------------

require("scripts/globals/mixins")
require("scripts/globals/status")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

local SOUND_VACUUM = 408
local SOUND_BLAST  = 410

g_mixins.families.cockatrice_ziz = function(zizMob)
    zizMob:addListener("WEAPONSKILL_STATE_EXIT", "COCKATRICE_ZIZ_ABILITY", function(mobArg, skillId)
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

    zizMob:addListener("EFFECT_GAIN", "COCKATRICE_ZIZ_SILENCE_GAIN", function(mobArg, effect)
        if effect:getType() == EFFECT_SILENCE then
            mobArg:setMobMod(MOBMOD_WEAPON_BONUS, 150)
        end
    end)

    zizMob:addListener("EFFECT_LOSE", "COCKATRICE_ZIZ_SILENCE_LOSE", function(mobArg, effect)
        if effect:getType() == EFFECT_SILENCE then
            mobArg:setMobMod(MOBMOD_WEAPON_BONUS, 0)
        end
    end)
end

return g_mixins.families.cockatrice_ziz
