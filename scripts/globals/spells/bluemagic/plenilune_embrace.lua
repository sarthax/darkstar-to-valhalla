-----------------------------------------
-- Spell: Plenilune Embrace
-- Restores HP for the target party member. Also grants Attack Boost and Magic
-- Attack Boost to the caster based on moon phase (fuller moon = more Attack,
-- less MAB) — same table as scripts/globals/spells/plenilune_embrace.lua.
-- Spell cost: 106 MP
-- Level: 76
-- Sources: scripts/globals/spells/plenilune_embrace.lua (moon table + caster buffs);
--          LSB scripts/actions/spells/blue/plenilune_embrace.lua ee1f794 (cure);
--          DSP magic_fruit.lua / wild_carrot.lua cure pattern
-----------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/magic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local duration = 90;
    local attBoost = 1;
    local magAttBoost = 1;
    -- Same moon table as scripts/globals/spells/plenilune_embrace.lua
    local moonPhase = VanadielMoonPhase();
    if (moonPhase <= 5) then
        magAttBoost = 15;
        attBoost = 1;
    elseif (moonPhase <= 25) then
        magAttBoost = 12;
        attBoost = 3;
    elseif (moonPhase <= 40) then
        magAttBoost = 10;
        attBoost = 5;
    elseif (moonPhase <= 60) then
        magAttBoost = 7;
        attBoost = 7;
    elseif (moonPhase <= 75) then
        magAttBoost = 5;
        attBoost = 10;
    elseif (moonPhase <= 90) then
        magAttBoost = 3;
        attBoost = 12;
    elseif (moonPhase <= 100) then
        magAttBoost = 1;
        attBoost = 15;
    end
    -- Buffs apply to the caster (existing SCH/BLU spell path), not the cure target
    caster:addStatusEffect(EFFECT_ATTACK_BOOST, attBoost, 0, duration);
    caster:addStatusEffect(EFFECT_MAGIC_ATK_BOOST, magAttBoost, 0, duration);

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
