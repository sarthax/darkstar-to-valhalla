-----------------------------------------
-- Spell: Benthic Typhoon
-- Delivers an area attack that lowers enemies' defense and magic defense. Damage varies with TP.
-- Spell cost: 56 MP
-- Monster Type: Vorageans
-- Spell Type: Physical (Piercing)
-- Blue Magic Points: 4
-- Stat Bonus: STR+2 VIT+2 DEX-1 AGI-1
-- Level: 83
-- Casting Time: 0.5 seconds
-- Recast Time: 51 seconds
-- Duration: 60 seconds
-- Skillchain Element(s): Gravitation / Transfixion
-- Combos: Skillchain Bonus
-- Sources: BG-Wiki Benthic_Typhoon (fTP 4.0/4.5/5.0, WSC 60% AGI,
--          DEF -10%, MDEF -10, 60s); LSB data/spells.yaml skillchain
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
    params.tpmod = TPMOD_DAMAGE;
    params.dmgtype = DMGTYPE_PIERCE;
    params.scattr = SC_GRAVITATION;
    params.scattr2 = SC_TRANSFIXION;
    params.numhits = 1;
    params.multiplier = 4.0;
    params.tp150 = 4.5;
    params.tp300 = 5.0;
    params.azuretp = 5.25;
    params.duppercap = 75;
    params.str_wsc = 0.0;
    params.dex_wsc = 0.0;
    params.vit_wsc = 0.0;
    params.agi_wsc = 0.60;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.0;
    params.chr_wsc = 0.0;

    local damage = BluePhysicalSpell(caster, target, spell, params);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);

    if (damage > 0) then
        local resistParams = {};
        resistParams.diff = caster:getStat(MOD_INT) - target:getStat(MOD_INT);
        resistParams.attribute = MOD_INT;
        resistParams.skillType = BLUE_SKILL;
        resistParams.bonus = 0;
        local resist = applyResistance(caster, target, spell, resistParams);
        if (resist > 0.5) then
            local duration = 60 * resist;
            target:addStatusEffect(EFFECT_DEFENSE_DOWN, 10, 0, duration);
            target:addStatusEffect(EFFECT_MAGIC_DEF_DOWN, 10, 0, duration);
        end
    end

    return damage;
end;
