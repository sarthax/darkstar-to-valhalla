-----------------------------------------
-- Spell: Plenilune Embrace
-- Restores HP for the target party member. Also grants Attack Boost and Magic Attack Boost
-- based on moon phase (inverted: fuller moon = more Attack%, less MAB).
-- Spell cost: 106 MP
-- Level: 76
-- Sources: BG-Wiki Plenilune_Embrace (cure ~Magic Fruit+100, moon ATTP/MAB table, 90s);
--          LSB scripts/actions/spells/blue/plenilune_embrace.lua ee1f794 (cure formula);
--          DSP magic_fruit.lua / wild_carrot.lua cure pattern
-----------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/magic");
-----------------------------------------

local function getPleniluneMoonBoosts()
    -- VanadielMoonPhase returns 0-100.
    -- BG-Wiki Plenilune_Embrace moon table (ATTP% / MATT); ATTP rounded to int %.
    local phase = VanadielMoonPhase();

    if (phase >= 90) then
        return 15, 1;   -- Full
    elseif (phase >= 75) then
        return 12, 3;   -- Gibbous 75-90 (~12.25% / ~2-3)
    elseif (phase >= 60) then
        return 10, 5;   -- Gibbous 60-75
    elseif (phase >= 40) then
        return 8, 7;    -- Quarter (~7.5% / ~6-7)
    elseif (phase >= 25) then
        return 5, 10;   -- Crescent 25-40 (~5.25%)
    elseif (phase >= 5) then
        return 5, 12;   -- Crescent 5-25 (~4.5%)
    else
        return 1, 15;   -- New
    end
end;

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local duration = 90;
    local atkBoost, mabBoost = getPleniluneMoonBoosts();

    target:addStatusEffect(EFFECT_ATTACK_BOOST, atkBoost, 0, duration);
    target:addStatusEffect(EFFECT_MAGIC_ATK_BOOST, mabBoost, 0, duration);

    -- Cure: Magic Fruit + ~100 HP before potency (BG-Wiki); LSB minCure 350 / constants
    local minCure = 350;
    local divisor = 0.6666;
    local constant = 230;
    local power = getCurePowerOld(caster);

    if (power > 559) then
        divisor = 2.8333;
        constant = 491.2;
    elseif (power > 319) then
        divisor = 1;
        constant = 310;
    end

    local final = getCureFinal(caster, spell, getBaseCureOld(power, divisor, constant), minCure, true);
    final = final + (final * (target:getMod(MOD_CURE_POTENCY_RCVD) / 100));

    if (target:getAllegiance() == caster:getAllegiance() and (target:getObjType() == TYPE_PC or target:getObjType() == TYPE_MOB)) then
        final = final * CURE_POWER;
    end

    local diff = (target:getMaxHP() - target:getHP());
    if (final > diff) then
        final = diff;
    end

    target:addHP(final);
    target:wakeUp();
    caster:updateEnmityFromCure(target, final);
    spell:setMsg(7);

    return final;
end;
