-----------------------------------
-- Hymnus (reraise) + optional CHR from AUGMENT_SONG_STAT
--
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------
function onEffectGain(target,effect)
    target:addMod(MOD_CHR, effect:getSubPower());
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
    if (target:getHP() <= 0) then
        target:sendReraise(effect:getPower());
    end
    target:delMod(MOD_CHR, effect:getSubPower());
end;
