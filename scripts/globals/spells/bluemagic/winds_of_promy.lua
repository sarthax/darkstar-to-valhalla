-----------------------------------------
-- Spell: Winds of Promyvion
-- Removes one detrimental magic effect for party members within area of effect.
-- Spell cost: 36 MP
-- Monster Type: Empty
-- Spell Type: Magical (Light)
-- Blue Magic Points: 5
-- Stat Bonus: MND+3 CHR-2
-- Level: 89
-- Casting Time: 2.5 seconds
-- Recast Time: 17.5 seconds
-- Combos: Auto Refresh
-- Sources: BG-Wiki Winds_of_Promy. (Erase-equivalent single dispel)
--          DSP scripts/globals/spells/erase.lua
-----------------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local effect = target:eraseStatusEffect();

    if (effect == EFFECT_NONE) then
        spell:setMsg(75);
    else
        spell:setMsg(341);
    end

    return effect;
end;
