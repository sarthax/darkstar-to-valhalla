-----------------------------------------
-- Spell: Fantod
-- Enhances attack and magic attack (stacks up to 10 casts; next-attack Boost-like).
-- Spell cost: 12 MP
-- Monster Type: Birds
-- Spell Type: Magical (Fire)
-- Blue Magic Points: 1
-- Stat Bonus: HP-10 DEX+2 AGI+2
-- Level: 85
-- Casting Time: 0.5 seconds
-- Recast Time: 10 seconds
-- Duration: 3 minutes or next attack (ATTP via EFFECT_BOOST)
-- Combos: Store TP
-- Sources: BG-Wiki Fantod (per-cast ATTP%/MATT table, cap 10 stacks, 180s)
-----------------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
-----------------------------------------

-- ATTP% and MATT by stack count (BG-Wiki). ATTP stored as integer percent.
local FANTOD_ATTP = { 3, 6, 9, 12, 15, 18, 21, 24, 27, 30 }; -- rounded from 2.7..29.7
local FANTOD_MATT = { 2, 4, 6, 8, 10, 12, 14, 16, 18, 20 };

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    -- Reset stack count if prior Fantod Boost already expired/consumed
    if (caster:hasStatusEffect(EFFECT_BOOST) == false) then
        caster:setLocalVar("fantod_stacks", 0);
    end

    local stacks = caster:getLocalVar("fantod_stacks");
    if (stacks < 0 or stacks > 10) then
        stacks = 0;
    end
    if (stacks >= 10) then
        spell:setMsg(75);
        return EFFECT_BOOST;
    end

    stacks = stacks + 1;
    caster:setLocalVar("fantod_stacks", stacks);

    local attp = FANTOD_ATTP[stacks];
    local matt = FANTOD_MATT[stacks];
    local duration = 180;

    -- Replace prior Fantod boosts with new stacked powers
    caster:delStatusEffect(EFFECT_BOOST);
    caster:delStatusEffect(EFFECT_MAGIC_ATK_BOOST);
    caster:addStatusEffect(EFFECT_BOOST, attp, 1, duration);
    caster:addStatusEffect(EFFECT_MAGIC_ATK_BOOST, matt, 0, duration);

    spell:setMsg(230);
    return EFFECT_BOOST;
end;
