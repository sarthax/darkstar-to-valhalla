-----------------------------------------
-- Spell: Auroral Drape
-- Silences and blinds enemies within range.
-- Spell cost: 51 MP
-- Monster Type: Empty
-- Spell Type: Magical (Wind)
-- Blue Magic Points: 4
-- Stat Bonus: INT+3 CHR-2
-- Level: 84
-- Casting Time: 4 seconds
-- Recast Time: 60 seconds
-- Duration: 40~60 seconds
-- Combos: Fast Cast
-- Sources: LSB ee1f794 scripts/actions/spells/blue/auroral_drape.lua
--          (Silence + BIND power 25 additional effect)
-----------------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/bluemagic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local params = {};
    params.diff = caster:getStat(MOD_INT) - target:getStat(MOD_INT);
    params.attribute = MOD_INT;
    params.skillType = BLUE_SKILL;
    params.bonus = 0;
    params.effect = EFFECT_SILENCE;
    local resist = applyResistanceEffect(caster, target, spell, params);
    local duration = (40 + math.random(0, 20)) * resist;
    local returnEffect = EFFECT_SILENCE;
    local applied = false;

    if (resist > 0.5) then
        if (target:addStatusEffect(EFFECT_SILENCE, 1, 0, duration)) then
            applied = true;
        end
        if (target:addStatusEffect(EFFECT_BIND, 25, 0, duration)) then
            applied = true;
        end
    end

    if (applied) then
        spell:setMsg(236);
    elseif (resist > 0.5) then
        spell:setMsg(75);
    else
        spell:setMsg(85);
    end

    return returnEffect;
end;
