-----------------------------------
-- Area: Misareaux Coast
--  Mob: Bloody Coffin
-- Quest NM: Call of the Sea
-- Ported from LSB ee1f794
-- Skipped: addImmunity(PETRIFY)
-- UDMG: LSB -7500 -> DSP -75 (75% reduction); 0 during cast/ability = full damage (intentional)
-----------------------------------
require("scripts/globals/status");

local function usingAbility(mob)
    local action = mob:getCurrentAction();
    if (action == ACTION_MAGIC_CASTING or action == ACTION_MAGIC_FINISH or
        action == ACTION_MOBABILITY_START or action == ACTION_MOBABILITY_USING) then
        return true;
    end
    return false;
end

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:addMod(MOD_SPELLINTERRUPT, 100);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    if (usingAbility(mob)) then
        mob:setMod(MOD_UDMGMAGIC, 0);
        mob:setMod(MOD_UDMGPHYS, 0);
    else
        -- 75% Damage Reduction
        mob:setMod(MOD_UDMGMAGIC, -75);
        mob:setMod(MOD_UDMGPHYS, -75);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
