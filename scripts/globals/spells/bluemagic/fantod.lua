-----------------------------------------
-- Spell: Fantod
-- Enhances attack and magic attack (stacks up to 10 casts).
-- Spell cost: 12 MP
-- Monster Type: Birds
-- Spell Type: Magical (Fire)
-- Blue Magic Points: 1
-- Stat Bonus: HP-10 DEX+2 AGI+2
-- Level: 85
-- Casting Time: 0.5 seconds
-- Recast Time: 10 seconds
-- Duration: until next attack (same as MNK Boost) or 180s max
-- Combos: Store TP
-- Sources: BG-Wiki Fantod (ATTP%/MATT by cast count, cap 10);
--          DSP scripts/globals/abilities/boost.lua + EFFECTFLAG_ATTACK
-- Note: DSP Mod::ATTP is int16 percent (battleentity.cpp ATT*ATTP/100),
--       so BG tenths (2.7..29.7) are stored as nearest whole percents.
-----------------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
-----------------------------------------

-- BG-Wiki cast table, ATTP rounded to nearest int% (engine cannot store tenths).
local FANTOD_ATTP = { 3, 6, 9, 12, 15, 18, 21, 24, 27, 30 }; -- from 2.7, 5.8, 9, 11.7, 14.8, 18, 20.7, 23.8, 27, 29.7
local FANTOD_MATT = { 2, 4, 6, 8, 10, 12, 14, 16, 18, 20 };

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    -- Reset stack count if prior Fantod Boost already expired/consumed on attack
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

    -- Replace prior Fantod powers. EFFECT_BOOST already has EFFECTFLAG_ATTACK
    -- in status_effects.sql (clears on dealing damage, same as MNK Boost).
    caster:delStatusEffect(EFFECT_BOOST);
    caster:delStatusEffect(EFFECT_MAGIC_ATK_BOOST);
    caster:addStatusEffect(EFFECT_BOOST, attp, 1, duration);
    caster:addStatusEffect(EFFECT_MAGIC_ATK_BOOST, matt, 0, duration);

    -- MAGIC_ATK_BOOST is not ATTACK-flagged by default; add it so MATT also
    -- drops on the next attack with the Boost (no engine change).
    local mattEffect = caster:getStatusEffect(EFFECT_MAGIC_ATK_BOOST);
    if (mattEffect ~= nil) then
        mattEffect:setFlag(EFFECTFLAG_ATTACK);
    end

    spell:setMsg(230);
    return EFFECT_BOOST;
end;
