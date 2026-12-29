-----------------------------------------
-- Spell: Vanity Dive
-- Damage varies with TP.
-- Spell cost: 58 MP
-- Monster Type: Empty
-- Spell Type: Physical (Slashing)
-- Blue Magic Points: 2
-- Stat Bonus: AGI+3 CHR-2
-- Level: 82
-- Casting Time: 0.5 seconds
-- Recast Time: 42.25 seconds
-- Skillchain Element(s): Scission / Transfixion
-- Combos: Accuracy Bonus
-- Sources: BG-Wiki Vanity_Dive (fTP 3.0/4.0/4.5, WSC 50% DEX, +66% attack,
--          +60 accuracy); LSB data/spells.yaml skillchain
-----------------------------------------
require("scripts/globals/magic");
require("scripts/globals/status");
require("scripts/globals/bluemagic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    -- Temporary attack/accuracy boost for this cast (BG-Wiki)
    caster:addMod(MOD_ATTP, 66);
    caster:addMod(MOD_ACC, 60);

    local params = {};
    params.tpmod = TPMOD_DAMAGE;
    params.dmgtype = DMGTYPE_SLASH;
    params.scattr = SC_SCISSION;
    params.scattr2 = SC_TRANSFIXION;
    params.numhits = 1;
    params.multiplier = 3.0;
    params.tp150 = 4.0;
    params.tp300 = 4.5;
    params.azuretp = 4.75;
    params.duppercap = 75;
    params.str_wsc = 0.0;
    params.dex_wsc = 0.50;
    params.vit_wsc = 0.0;
    params.agi_wsc = 0.0;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.0;
    params.chr_wsc = 0.0;

    local damage = BluePhysicalSpell(caster, target, spell, params);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);

    caster:delMod(MOD_ATTP, 66);
    caster:delMod(MOD_ACC, 60);

    return damage;
end;
