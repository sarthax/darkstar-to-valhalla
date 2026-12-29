-----------------------------------------
-- Spell: Empty Thrash
-- Delivers an area attack. Accuracy varies with TP.
-- Spell cost: 33 MP
-- Monster Type: Empty
-- Spell Type: Physical (Slashing)
-- Blue Magic Points: 3
-- Stat Bonus: STR+3 CHR-2
-- Level: 87
-- Casting Time: 0.5 seconds
-- Recast Time: 40.75 seconds
-- Skillchain Element(s): Compression / Scission
-- Combos: Double Attack, Triple Attack
-- Sources: LSB scripts/actions/spells/blue/empty_thrash.lua ee1f794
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
    params.tpmod = TPMOD_ACC;
    params.dmgtype = DMGTYPE_SLASH;
    params.scattr = SC_COMPRESSION;
    params.scattr2 = SC_SCISSION;
    params.numhits = 1;
    params.multiplier = 2.0;
    params.tp150 = 2.0;
    params.tp300 = 2.0;
    params.azuretp = 2.0;
    params.duppercap = 33;
    params.str_wsc = 0.5;
    params.dex_wsc = 0.0;
    params.vit_wsc = 0.0;
    params.agi_wsc = 0.0;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.0;
    params.chr_wsc = 0.0;

    local damage = BluePhysicalSpell(caster, target, spell, params);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);
    return damage;
end;
