-----------------------------------------
-- Spell: Dream Flower
-- Puts all enemies within range to sleep.
-- Spell cost: 68 MP
-- Monster Type: Plantoid
-- Spell Type: Magical (Dark)
-- Blue Magic Points: 3
-- Stat Bonus: HP+5 MP+5 CHR+2
-- Level: 87
-- Casting Time: 2.5 seconds
-- Recast Time: 45 seconds
-- Duration: 90~120 seconds
-- Combos: Magic Attack Bonus
-- Sources: LSB scripts/actions/spells/blue/dream_flower.lua ee1f794
--          (duration cites wiki.ffo.jp/html/5502.html)
-----------------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/bluemagic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local typeEffect = EFFECT_SLEEP_I;
    local params = {};
    params.diff = caster:getStat(MOD_INT) - target:getStat(MOD_INT);
    params.attribute = MOD_INT;
    params.skillType = BLUE_SKILL;
    params.bonus = 0;
    params.effect = typeEffect;
    local resist = applyResistanceEffect(caster, target, spell, params);
    local duration = 90 * resist;

    if (resist > 0.5) then
        if (target:addStatusEffect(typeEffect,1,0,duration)) then
            spell:setMsg(236);
        else
            spell:setMsg(75);
        end
    else
        spell:setMsg(85);
    end

    return typeEffect;
end;
