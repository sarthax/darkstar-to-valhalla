-----------------------------------------
-- Spell: Acrid Stream
-- Deals water damage to enemies within a fan-shaped area. Additional effect: Magic Defense Down.
-- Spell cost: 89 MP
-- Monster Type: Vorageans
-- Spell Type: Magical (Water)
-- Blue Magic Points: 3
-- Stat Bonus: DEX+2 MND+2
-- Level: 77
-- Casting Time: 3 seconds
-- Recast Time: 23 seconds
-- Duration: 120 seconds
-- Combos: Double Attack
-- Sources: BG-Wiki Acrid_Stream (fTP 2.296875, 2.0 dINT, WSC 30% MND, MDEF -10, 120s)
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
    params.multiplier = 2.296875;
    params.tMultiplier = 2.0;
    params.duppercap = 75;
    params.str_wsc = 0.0;
    params.dex_wsc = 0.0;
    params.vit_wsc = 0.0;
    params.agi_wsc = 0.0;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.30;
    params.chr_wsc = 0.0;

    local damage = BlueMagicalSpell(caster, target, spell, params, INT_BASED);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);

    if (damage > 0) then
        local resistParams = {};
        resistParams.diff = caster:getStat(MOD_INT) - target:getStat(MOD_INT);
        resistParams.attribute = MOD_INT;
        resistParams.skillType = BLUE_SKILL;
        resistParams.bonus = 0;
        resistParams.effect = EFFECT_MAGIC_DEF_DOWN;
        local resist = applyResistanceEffect(caster, target, spell, resistParams);
        if (resist > 0.5) then
            -- Does not overwrite itself (BG-Wiki)
            if (target:hasStatusEffect(EFFECT_MAGIC_DEF_DOWN) == false) then
                target:addStatusEffect(EFFECT_MAGIC_DEF_DOWN, 10, 0, 120 * resist);
            end
        end
    end

    return damage;
end;
