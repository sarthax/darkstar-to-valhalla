-----------------------------------------
-- Spell: Demoralizing Roar
-- Weakens the attack of enemies within range.
-- Spell cost: 46 MP
-- Monster Type: Lizards
-- Spell Type: Magical (Water)
-- Blue Magic Points: 4
-- Stat Bonus: STR-2 VIT+3
-- Level: 80
-- Casting Time: 2.75 seconds
-- Recast Time: 25 seconds
-- Duration: 30 seconds
-- Combos: Double Attack
-- Sources: BG-Wiki Demoralizing_Roar (-20% Attack, 30s)
-----------------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/bluemagic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local typeEffect = EFFECT_ATTACK_DOWN;
    local params = {};
    params.diff = caster:getStat(MOD_INT) - target:getStat(MOD_INT);
    params.attribute = MOD_INT;
    params.skillType = BLUE_SKILL;
    params.bonus = 0;
    params.effect = typeEffect;
    local resist = applyResistanceEffect(caster, target, spell, params);
    local duration = 30 * resist;

    if (resist > 0.5) then
        if (target:addStatusEffect(typeEffect, 20, 0, duration)) then
            spell:setMsg(236);
        else
            spell:setMsg(75);
        end
    else
        spell:setMsg(85);
    end

    return typeEffect;
end;
