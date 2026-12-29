-----------------------------------------
-- Spell: Whirl of Rage
-- Delivers an area attack that stuns enemies. Damage varies with TP.
-- Spell cost: 73 MP
-- Monster Type: Arcana
-- Spell Type: Physical (Slashing)
-- Blue Magic Points: 2
-- Stat Bonus: STR+2 DEX+2
-- Level: 83
-- Casting Time: 1 second
-- Recast Time: 30 seconds
-- Skillchain Element(s): Scission / Detonation
-- Combos: Zanshin
-- Sources: LSB scripts/actions/spells/blue/whirl_of_rage.lua ee1f794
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
    params.dmgtype = DMGTYPE_SLASH;
    params.scattr = SC_SCISSION;
    params.scattr2 = SC_DETONATION;
    params.numhits = 1;
    params.multiplier = 3.0;
    params.tp150 = 3.5;
    params.tp300 = 4.0;
    params.azuretp = 4.25;
    params.duppercap = 83;
    params.str_wsc = 0.3;
    params.dex_wsc = 0.0;
    params.vit_wsc = 0.0;
    params.agi_wsc = 0.0;
    params.int_wsc = 0.0;
    params.mnd_wsc = 0.3;
    params.chr_wsc = 0.0;

    local damage = BluePhysicalSpell(caster, target, spell, params);
    damage = BlueFinalAdjustments(caster, target, spell, damage, params);

    if (damage > 0) then
        local resistParams = {};
        resistParams.diff = caster:getStat(MOD_INT) - target:getStat(MOD_INT);
        resistParams.attribute = MOD_INT;
        resistParams.skillType = BLUE_SKILL;
        resistParams.bonus = 0;
        resistParams.effect = EFFECT_STUN;
        local resist = applyResistanceEffect(caster, target, spell, resistParams);
        if (resist > 0.25) then
            target:addStatusEffect(EFFECT_STUN, 1, 0, 5 * resist);
        end
    end

    return damage;
end;
