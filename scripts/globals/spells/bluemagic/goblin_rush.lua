-----------------------------------------
-- Spell: Goblin Rush
-- Delivers a threefold attack. Accuracy varies with TP.
-- Spell cost: 81 MP
-- Monster Type: Beastmen
-- Spell Type: Physical (Blunt)
-- Blue Magic Points: 3
-- Stat Bonus: HP+10 DEX+3 MND-3
-- Level: 81
-- Casting Time: 0.5 seconds
-- Recast Time: 25.5 seconds
-- Skillchain Element(s): Fusion / Impaction
-- Combos: Skillchain Bonus
-- Sources: LSB scripts/actions/spells/blue/goblin_rush.lua ee1f794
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
    params.dmgtype = DMGTYPE_BLUNT;
    params.scattr = SC_FUSION;
    params.scattr2 = SC_IMPACTION;
    params.numhits = 3;
    params.multiplier = 1.25;
    params.tp150 = 1.25;
    params.tp300 = 1.25;
    params.azuretp = 1.25;
    params.duppercap = 75;
    params.str_wsc = 0.30;
    params.dex_wsc = 0.30;
    params.vit_wsc = 0.0;
    params.agi_wsc = 0.0;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.0;
    params.chr_wsc = 0.0;

    local damage = BluePhysicalSpell(caster, target, spell, params);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);
    return damage;
end;
