-----------------------------------
-- Colibri that copy spells cast on them (LSB ee1f794 colibri_mimic).
-- DSP adaptations: COMBAT_TICK -> TICK; GetSystemTime -> os.time();
-- AnimationSub() get/set (not get/setAnimationSub); SPELLGROUP_BLUE / EFFECT_SILENCE.
-- AnimationSub 4 = closed beak, 5 = open beak (LSB); outdoor Colibri scripts that
-- already implement mimic inline with 0/1 are left unchanged.
-----------------------------------

require("scripts/globals/mixins")
require("scripts/globals/magic")
require("scripts/globals/status")

g_mixins = g_mixins or {}
g_mixins.families = g_mixins.families or {}

g_mixins.families.colibri_mimic = function(colibriMob)
    local closedBeak = 4
    local openBeak = 5

    colibriMob:addListener("MAGIC_TAKE", "COLIBRI_MIMIC_MAGIC_TAKE", function(target, caster, spell)
        if (
            target:AnimationSub() ~= openBeak
            and spell:tookEffect()
            and (caster:isPC() or caster:isPet())
            and (spell:getSpellGroup() ~= SPELLGROUP_BLUE or target:getLocalVar("[colibri]reflect_blue_magic") == 1)
        ) then
            target:setLocalVar("[colibri]spellToMimic", spell:getID())
            target:setLocalVar("[colibri]castTime", os.time() + 6)
            target:AnimationSub(openBeak)
        end
    end)

    colibriMob:addListener("TICK", "COLIBRI_MIMIC_TICK", function(mob)
        local spellToMimic = mob:getLocalVar("[colibri]spellToMimic")
        local castTime = mob:getLocalVar("[colibri]castTime")

        if mob:AnimationSub() == openBeak then
            if (
                spellToMimic > 0
                and os.time() > castTime
                and not mob:hasStatusEffect(EFFECT_SILENCE)
                and not mob:hasPreventActionEffect()
            ) then
                mob:castSpell(spellToMimic)
                mob:setLocalVar("[colibri]spellToMimic", 0)
                mob:setLocalVar("[colibri]castTime", 0)
                mob:AnimationSub(closedBeak)
            end
        end
    end)
end

return g_mixins.families.colibri_mimic
