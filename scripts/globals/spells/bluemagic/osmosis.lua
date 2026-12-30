-----------------------------------------
-- Spell: Osmosis
-- Steals an enemy's HP and one beneficial status effect. Ineffective against undead.
-- Spell cost: 47 MP
-- Monster Type: Vorageans
-- Spell Type: Magical (Dark)
-- Blue Magic Points: 5
-- Stat Bonus: MND+3 CHR-2
-- Level: 84
-- Casting Time: 6 seconds
-- Recast Time: 120 seconds
-- Combos: Magic Defense Bonus
-- Sources: BG-Wiki Osmosis (drain = (BLU skill x 0.11) x 7; steal one buff);
--          DSP digest.lua / voracious_trunk.lua patterns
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
    -- Ineffective against undead: skip buff steal and HP drain
    if (target:isUndead()) then
        spell:setMsg(75);
        return 0;
    end

    -- Buff steal cannot miss (BG), then HP drain
    local effect = target:stealStatusEffect();
    if (effect ~= nil) then
        if (caster:hasStatusEffect(effect:getType()) == false) then
            caster:addStatusEffect(effect:getType(), effect:getPower(), effect:getTickCount(), effect:getDuration());
        end
    end

    local dmg = (caster:getSkillLevel(BLUE_SKILL) * 0.11) * 7;
    local params = {};
    params.diff = caster:getStat(MOD_MND) - target:getStat(MOD_MND);
    params.attribute = MOD_MND;
    params.skillType = BLUE_SKILL;
    params.bonus = 0;
    local resist = applyResistance(caster, target, spell, params);
    dmg = dmg * resist;
    dmg = addBonuses(caster, spell, target, dmg);
    dmg = adjustForTarget(target, dmg, spell:getElement());

    if (dmg < 0) then
        dmg = 0;
    end

    if (target:getHP() < dmg) then
        dmg = target:getHP();
    end

    dmg = BlueFinalAdjustments(caster, target, spell, dmg);
    caster:addHP(dmg);

    if (effect ~= nil) then
        spell:setMsg(msgBasic.EFFECT_DRAINED);
        return effect:getType();
    end

    return dmg;
end;
