-----------------------------------
-- Area: Qu'Bia Arena
--   NM: Nephiyl Moatfiller
-- Ported from LSB ee1f794 (BCNM: Demolition Squad — BST charm 2-hour, no pet)
-- Skipped: addImmunity Lua, xi.hunts
-- Charm mobskill id 710 from sql/mob_skills.sql
-----------------------------------
require("scripts/globals/status");

local CHARM_SKILL = 710;

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP — DB-only
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setLocalVar("charmUsed", 0);
    mob:setLocalVar("twoHourHpPercent", math.random(40, 60));
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    if (mob:getLocalVar("charmUsed") ~= 0) then
        return;
    end
    if (mob:getHPP() <= mob:getLocalVar("twoHourHpPercent")) then
        mob:useMobAbility(CHARM_SKILL);
        mob:setLocalVar("charmUsed", 1);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
