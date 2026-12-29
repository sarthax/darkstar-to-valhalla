-----------------------------------------
-- Spell: Thermal Pulse
-- Deals Fire damage to enemies within area of effect. Additional effect: Blindness.
-- Spell cost: 151 MP
-- Monster Type: Vermin
-- Spell Type: Magical (Fire)
-- Blue Magic Points: 3
-- Stat Bonus: VIT+2
-- Level: 86
-- Casting Time: 5.5 seconds
-- Recast Time: 70 seconds
-- Combos: Attack Bonus
-- Sources: LSB scripts/actions/spells/blue/thermal_pulse.lua ee1f794
--          (dStat multiplier cites ffxiah beast-within guide / wiki.ffo.jp/html/22468.html)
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
    params.tMultiplier = 4.0;
    params.duppercap = 100;
    params.str_wsc = 0.0;
    params.dex_wsc = 0.0;
    params.vit_wsc = 0.4;
    params.agi_wsc = 0.0;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.0;
    params.chr_wsc = 0.0;

    local damage = BlueMagicalSpell(caster, target, spell, params, INT_BASED);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);

    if (damage > 0) then
        local resistParams = {};
        resistParams.diff = caster:getStat(MOD_INT) - target:getStat(MOD_INT);
        resistParams.attribute = MOD_INT;
        resistParams.skillType = BLUE_SKILL;
        resistParams.bonus = 0;
        resistParams.effect = EFFECT_BLINDNESS;
        local resist = applyResistanceEffect(caster, target, spell, resistParams);
        if (resist > 0.5) then
            -- LSB thermal_pulse.lua: Blindness power 25, duration 60
            target:delStatusEffect(EFFECT_BLINDNESS);
            target:addStatusEffect(EFFECT_BLINDNESS, 25, 0, 60 * resist);
        end
    end

    return damage;
end;
