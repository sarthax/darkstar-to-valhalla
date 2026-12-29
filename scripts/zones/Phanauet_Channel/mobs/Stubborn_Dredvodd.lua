-----------------------------------
-- Area: Phanauet Channel
--   NM: Stubborn Dredvodd
-- Ported from LSB ee1f794: MAGIC_COOL 45, barge spawn FX, wyvern recall
-- Pet: sql/mob_pets.sql 16781327 → Orcs_Wyvern 16781328
-----------------------------------
require("scripts/globals/status");

local CALL_WYVERN = 732;

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 45);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- Burn the 21–24 hour window the instant it appears, so a pop that nobody
    -- stays aboard to kill still consumes the cooldown until it can show again.
    -- Zone.lua rolls against this local var (LSB ee1f794).
    mob:setLocalVar("cooldown", os.time() + math.random(75600, 86400));

    -- Emerge onto the barge: invisible/untargetable + stunned 3s, then targetable
    mob:hideName(true);
    mob:untargetable(true);
    mob:AnimationSub(0);
    mob:stun(3000);
    mob:timer(1000, function(mobArg)
        mobArg:AnimationSub(1);
    end);
    mob:timer(3000, function(mobArg)
        mobArg:hideName(false);
        mobArg:untargetable(false);
    end);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    mob:setLocalVar("wyvernRecall", os.time() + 15);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    if (mob:hasPet() == false and os.time() >= mob:getLocalVar("wyvernRecall")) then
        mob:setLocalVar("wyvernRecall", os.time() + 5);
        mob:useMobAbility(CALL_WYVERN);
        if (mob:getPet() == nil) then
            mob:spawnPet();
        end
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
