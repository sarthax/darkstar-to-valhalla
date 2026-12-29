-----------------------------------------
-- Spell: Charged Whisker
-- Deals Lightning damage to enemies within area of effect.
-- Spell cost: 183 MP
-- Monster Type: Beast
-- Spell Type: Magical (Lightning)
-- Blue Magic Points: 4
-- Stat Bonus: HP-10 DEX+2 INT+2
-- Level: 88
-- Casting Time: 5 seconds
-- Recast Time: 85 seconds
-- Magic Bursts on: Reverberation, Distortion, and Darkness
-- Combos: Gilfinder, Treasure Hunter
-- Sources: LSB scripts/actions/spells/blue/charged_whisker.lua ee1f794
-----------------------------------------
require("scripts/globals/magic");
require("scripts/globals/status");
require("scripts/globals/bluemagic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local params = {};
    params.multiplier = 2.0;
    params.tMultiplier = 4.5;
    params.duppercap = 100;
    params.str_wsc = 0.0;
    params.dex_wsc = 0.5;
    params.vit_wsc = 0.0;
    params.agi_wsc = 0.0;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.0;
    params.chr_wsc = 0.0;

    local damage = BlueMagicalSpell(caster, target, spell, params, INT_BASED);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);
    return damage;
end;
