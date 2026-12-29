-----------------------------------
--
-- EFFECT_IMPETUS
-- Stacks ATT +2 / crit rate +1 per successful attack round (DSP has ATTACK
-- listener, not per-swing MELEE_SWING_HIT). Caps at 50 stacks.
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addListener("ATTACK", "IMPETUS_ATTACK", function(actor, targetArg, action)
        local effectArg = actor:getStatusEffect(EFFECT_IMPETUS);
        if (effectArg == nil) then
            return;
        end

        local stacks = effectArg:getPower();
        if (stacks >= 50) then
            return;
        end

        effectArg:setPower(stacks + 1);
        actor:addMod(MOD_ATT, 2);
        actor:addMod(MOD_CRITHITRATE, 1);
    end);
end;

-----------------------------------
-- onEffectTick Action
-----------------------------------

function onEffectTick(target,effect)
end;

-----------------------------------
-- onEffectLose Action
-----------------------------------

function onEffectLose(target,effect)
    target:removeListener("IMPETUS_ATTACK");
    local stacks = effect:getPower();
    if (stacks > 0) then
        target:delMod(MOD_ATT, 2 * stacks);
        target:delMod(MOD_CRITHITRATE, stacks);
    end
end;
