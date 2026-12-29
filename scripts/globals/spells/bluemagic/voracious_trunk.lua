-----------------------------------------
-- Spell: Voracious Trunk
-- Steals an enemy's buff.
-- Spell cost: 72 MP
-- Monster Type: Beasts
-- Spell Type: Magical (Wind)
-- Blue Magic Points: 4
-- Stat Bonus: AGI+2
-- Level: 72
-- Casting Time: 10 seconds
-- Recast Time: 56 seconds
-- Combos: Auto Refresh
-- Sources: LSB scripts/actions/spells/blue/voracious_trunk.lua ee1f794;
--          DSP stealStatusEffect pattern from scripts/globals/mobskills/osmosis.lua
-----------------------------------------
require("scripts/globals/magic");
require("scripts/globals/status");
require("scripts/globals/bluemagic");
require("scripts/globals/msg");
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
    local resist = applyResistance(caster, target, spell, params);

    if (resist >= 0.5) then
        local effect = target:stealStatusEffect();
        if (effect ~= nil) then
            if (caster:hasStatusEffect(effect:getType()) == false) then
                caster:addStatusEffect(effect:getType(), effect:getPower(), effect:getTickCount(), effect:getDuration());
            end
            spell:setMsg(msgBasic.EFFECT_DRAINED);
            return effect:getType();
        else
            spell:setMsg(75);
            return 0;
        end
    else
        spell:setMsg(85);
        return 0;
    end
end;
