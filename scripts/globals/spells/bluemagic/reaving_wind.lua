-----------------------------------------
-- Spell: Reaving Wind
-- Reduces TP for enemies within range.
-- Spell cost: 84 MP
-- Monster Type: Birds
-- Spell Type: Magical (Wind)
-- Blue Magic Points: 4
-- Stat Bonus: STR+2 AGI+2
-- Level: 90
-- Casting Time: 4 seconds
-- Recast Time: 90 seconds
-- Combos: Magic Burst Bonus
-- Sources: BG-Wiki Reaving_Wind (-1000 TP; correlation -750 Amorph / -1250 Aquan)
--          DSP feather_tickle.lua delTP pattern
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
    local resist = applyResistance(caster, target, spell, params);

    -- Base -1000 TP; Amorph -750 / Aquan -1250 per BG-Wiki (Bird family vs target)
    local power = 1000;
    local family = target:getSystem();
    if (family == SYSTEM_AMORPH) then
        power = 750;
    elseif (family == SYSTEM_AQUAN) then
        power = 1250;
    end
    power = math.floor(power * resist);

    if (target:getTP() == 0 or power <= 0) then
        spell:setMsg(75);
        return 0;
    end

    target:delTP(power);
    spell:setMsg(431);
    return power;
end;
