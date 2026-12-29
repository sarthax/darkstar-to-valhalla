-----------------------------------
-- Area: Den of Rancor
--   NM: Ogama
-- Ported from LSB ee1f794: MAIN_DMG_RATING of level+2 at or below 50% HP.
-- Immunities: DB-only (pool 2948).
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 12000);
    mob:setMobMod(MOBMOD_GIL_MAX, 12000);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    local mobHPP = mob:getHPP();
    local applied = mob:getLocalVar("appliedDmgBoost");

    if (mobHPP <= 50 and applied == 0) then
        mob:addMod(MOD_MAIN_DMG_RATING, mob:getMainLvl() + 2);
        mob:setLocalVar("appliedDmgBoost", 1);
    elseif (mobHPP > 50 and applied == 1) then
        mob:delMod(MOD_MAIN_DMG_RATING, mob:getMainLvl() + 2);
        mob:setLocalVar("appliedDmgBoost", 0);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
