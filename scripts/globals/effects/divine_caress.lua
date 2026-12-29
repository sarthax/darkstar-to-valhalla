-----------------------------------
--
-- EFFECT_DIVINE_CARESS_I / EFFECT_DIVINE_CARESS_II
--
-----------------------------------

require("scripts/globals/status");

local caressMods = {
    MOD_SLEEPRES, MOD_POISONRES, MOD_PARALYZERES, MOD_BLINDRES, MOD_SILENCERES,
    MOD_VIRUSRES, MOD_PETRIFYRES, MOD_BINDRES, MOD_CURSERES, MOD_GRAVITYRES,
    MOD_SLOWRES, MOD_STUNRES, MOD_CHARMRES, MOD_AMNESIARES, MOD_LULLABYRES,
};

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    if (effect:getType() == EFFECT_DIVINE_CARESS_II) then
        for _, modId in ipairs(caressMods) do
            target:addMod(modId, 98);
        end
    end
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
    if (effect:getType() == EFFECT_DIVINE_CARESS_II) then
        for _, modId in ipairs(caressMods) do
            target:delMod(modId, 98);
        end
    end
end;
