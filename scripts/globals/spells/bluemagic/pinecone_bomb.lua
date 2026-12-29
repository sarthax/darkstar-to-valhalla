-----------------------------------------
-- Spell: Pinecone Bomb
-- Additional effect: Sleep. Duration of effect varies with TP.
-- Spell cost: 48 MP
-- Monster Type: Plantoids
-- Spell Type: Physical (Piercing)
-- Blue Magic Points: 2
-- Stat Bonus: STR+1
-- Level: 36
-- Casting Time: 2.5 seconds
-- Recast Time: 26.5 seconds
-- Skillchain Element(s): Liquefaction
-- Combos: None
-- Sources: LSB scripts/actions/spells/blue/pinecone_bomb.lua ee1f794 (ftp/WSC/cap)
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
    params.tpmod = TPMOD_DAMAGE; -- sleep duration handled separately (no TPMOD_DURATION in DSP)
    params.dmgtype = DMGTYPE_PIERCE;
    params.scattr = SC_LIQUEFACTION;
    params.numhits = 1;
    params.multiplier = 2.25;
    params.tp150 = 2.25;
    params.tp300 = 2.25;
    params.azuretp = 2.25;
    params.duppercap = 37;
    params.str_wsc = 0.2;
    params.dex_wsc = 0.0;
    params.vit_wsc = 0.0;
    params.agi_wsc = 0.2;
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
        resistParams.effect = EFFECT_SLEEP_I;
        local resist = applyResistanceEffect(caster, target, spell, resistParams);
        -- LSB base sleep duration 90s (TP/Azure scaling left for live verify)
        local duration = 90 * resist;

        if (resist > 0.5) then
            target:delStatusEffect(EFFECT_SLEEP_I);
            target:addStatusEffect(EFFECT_SLEEP_I, 1, 0, duration);
        end
    end

    return damage;
end;
