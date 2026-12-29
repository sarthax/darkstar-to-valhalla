-----------------------------------------
-- Spell: Quadratic Continuum
-- Delivers a fourfold attack. Damage varies with TP.
-- Spell cost: 91 MP
-- Monster Type: Empty
-- Spell Type: Physical (Piercing)
-- Blue Magic Points: 4
-- Stat Bonus: DEX+3, CHR-2
-- Level: 85
-- Casting Time: 1.0 seconds
-- Recast Time: 31.75 seconds
-- Skillchain Element(s): Distortion / Scission
-- Combos: Dual Wield
-----------------------------------------
require("scripts/globals/magic");
require("scripts/globals/status");
require("scripts/globals/bluemagic");

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local params = {};
    params.tpmod = TPMOD_DAMAGE;
    params.dmgtype = DMGTYPE_PIERCE;
    params.scattr = SC_DISTORTION;
    params.numhits = 4;
    params.multiplier = 1.25;
    params.tp150 = 1.50;
    params.tp300 = 1.75;
    params.azuretp = 2.00;
    params.duppercap = 75;
    params.str_wsc = 0.32;
    params.dex_wsc = 0.0;
    params.vit_wsc = 0.32;
    params.agi_wsc = 0.0;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.0;
    params.chr_wsc = 0.0;

    local damage = BluePhysicalSpell(caster, target, spell, params);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);
    return damage;
end;
