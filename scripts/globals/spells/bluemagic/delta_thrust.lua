-----------------------------------------
-- Spell: Delta Thrust
-- Delivers a threefold attack. Additional effect: Plague.
-- Spell cost: 28 MP
-- Monster Type: Lizard
-- Spell Type: Physical (Slashing)
-- Blue Magic Points: 2
-- Stat Bonus: HP+15 MP-5 INT-1
-- Level: 89
-- Casting Time: 0.5 seconds
-- Recast Time: 15.0 seconds
-- Skillchain Element(s): Liquefaction / Detonation
-- Combos: Dual Wield
-- Sources: LSB scripts/actions/spells/blue/delta_thrust.lua ee1f794
--          (plague power/tick/duration note cites wiki.ffo.jp/html/22338.html)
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
    params.scattr = SC_LIQUEFACTION;
    params.scattr2 = SC_DETONATION;
    params.numhits = 3;
    params.multiplier = 1.0;
    params.tp150 = 1.0;
    params.tp300 = 1.0;
    params.azuretp = 1.0;
    params.duppercap = 75;
    params.str_wsc = 0.20;
    params.dex_wsc = 0.0;
    params.vit_wsc = 0.50;
    params.agi_wsc = 0.0;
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
        resistParams.effect = EFFECT_PLAGUE;
        local resist = applyResistanceEffect(caster, target, spell, resistParams);
        if (resist > 0.5) then
            local duration = 30 + math.random(0, 30);
            target:delStatusEffect(EFFECT_PLAGUE);
            target:addStatusEffect(EFFECT_PLAGUE, 10, 3, duration * resist);
        end
    end

    return damage;
end;
