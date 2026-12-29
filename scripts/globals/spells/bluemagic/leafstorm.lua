-----------------------------------------
-- Spell: Leafstorm
-- Deals wind damage to enemies within range.
-- Spell cost: 132 MP
-- Monster Type: Plantoids
-- Spell Type: Magical (Wind)
-- Blue Magic Points: 4
-- Stat Bonus: MP+3 MND+1 CHR+1
-- Level: 77
-- Casting Time: 6 seconds
-- Recast Time: 65 seconds
-- Combos: Magic Burst Bonus
-- Sources: BG-Wiki Leafstorm (fTP 2.75, 2.0 dINT, WSC 30% STR)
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
    params.multiplier = 2.75;
    params.tMultiplier = 2.0;
    params.duppercap = 75;
    params.str_wsc = 0.30;
    params.dex_wsc = 0.0;
    params.vit_wsc = 0.0;
    params.agi_wsc = 0.0;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.0;
    params.chr_wsc = 0.0;

    local damage = BlueMagicalSpell(caster, target, spell, params, INT_BASED);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);
    return damage;
end;
