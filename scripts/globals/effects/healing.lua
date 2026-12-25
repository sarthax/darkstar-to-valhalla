-----------------------------------
--
--  EFFECT_HEALING
--
--    Activated through the /heal command
-----------------------------------

require("scripts/globals/status");
require("scripts/globals/settings");
require("scripts/globals/abyssea_lights");
require("scripts/globals/mog_tablets");
require("scripts/globals/dances_with_luopans");
require("scripts/globals/voidwalker");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:setAnimation(33);
    DWL.onHealingGain(target);
    if (target:hasStatusEffect(EFFECT_VISITANT) and isAbysseaLightZone(target:getZoneID())) then
        displayAbysseaLights(target);
    end

    if (target:getObjType() == TYPE_PC) then
        voidwalker.onHealing(target);
    end
end;

-----------------------------------
-- onEffectTick Action
-----------------------------------

function onEffectTick(target,effect)

    local healtime = effect:getTickCount();

    MOG_TABLET.onHealTick(target, healtime - 1); -- Swift Shoes Super Kupower
    DWL.onHealingTick(target);

    if (healtime > 1) then
        -- curse II also known as "zombie"
        if (not(target:hasStatusEffect(EFFECT_DISEASE)) and target:hasStatusEffect(EFFECT_PLAGUE) == false and target:hasStatusEffect(EFFECT_CURSE_II) == false) then
            local healHP = 0;
            if (target:getContinentID() == 1 and target:hasStatusEffect(EFFECT_SIGNET)) then
                healHP = 10+(3*math.floor(target:getMainLvl()/10))+(healtime-2)*(1+math.floor(target:getMaxHP()/300))+(target:getMod(MOD_HPHEAL));
            else
                target:addTP(HEALING_TP_CHANGE);
                healHP = 10+(healtime-2)+(target:getMod(MOD_HPHEAL));
            end

            -- Records of Eminence 4: Heal without magic
            if (healHP > 0 and target:getObjType() == TYPE_PC and target:getEminenceProgress(4) and target:getHPP() < 100) then
                roeOnRecordTrigger(target, 4);
            end

            target:addHP(healHP);
            target:updateEnmityFromCure(target, healHP);

         -- Each rank of Clear Mind provides +3 hMP (via MOD_MPHEAL)
         -- Each tic of healing should be +1mp more than the last
         -- Clear Mind III increases this to +2, and Clear Mind V to +3 (via MOD_CLEAR_MIND)
            target:addMP(12+((healtime-2) * (1+target:getMod(MOD_CLEAR_MIND)))+(target:getMod(MOD_MPHEAL)));
        end
    end

end;

-----------------------------------
-- onEffectLose Action
-----------------------------------

function onEffectLose(target,effect)
    target:setAnimation(0);
    DWL.onHealingLose(target);
    target:delStatusEffect(EFFECT_LEAVEGAME);
end;
