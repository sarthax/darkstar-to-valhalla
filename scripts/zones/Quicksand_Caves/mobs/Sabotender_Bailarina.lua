-----------------------------------
-- Area: Quicksand Caves
--   NM: Sabotender Bailarina
-- Ported from LSB ee1f794
-- Daytime REGEN 30; below 40% HP clears skill list; multi-needle TP bursts
-- Skills: 1000_needles=322, photosynthesis_sabotender=324 (sql/mob_skills.sql)
-- Skipped: xi.hunts. Spawn group currently shares Mimic pool 2664 — script-only.
-----------------------------------
require("scripts/globals/status");

local SKILL_THOUSAND_NEEDLES = 322;
local SKILL_PHOTOSYNTHESIS = 324;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    local lifePercent = mob:getHPP();
    local phase = mob:getLocalVar("phase");
    local mobTP = mob:getTP();
    local currentTime = VanadielHour();

    if (currentTime >= 6 and currentTime <= 18) then
        mob:setMod(MOD_REGEN, 30);
    else
        mob:setMod(MOD_REGEN, 0);
    end

    if (lifePercent < 40 and phase == 0) then
        mob:setMobMod(MOBMOD_SKILL_LIST, 0);
        mob:setLocalVar("phase", 1);
        phase = 1;
    end

    if (lifePercent < 20 and phase == 1) then
        mob:setLocalVar("phase", 2);
        phase = 2;
    end

    if (phase == 1 and mobTP >= 1000) then
        mob:setLocalVar("1000", 2);
    end

    if (phase == 2 and mobTP >= 1000) then
        mob:setLocalVar("1000", 3);
    end

    local burst = mob:getLocalVar("1000");
    if (burst == 3 or burst == 2 or burst == 1) then
        local move = math.random(1, 2);
        if (move == 1 and currentTime >= 6 and currentTime <= 18) then
            mob:useMobAbility(SKILL_PHOTOSYNTHESIS);
        else
            mob:useMobAbility(SKILL_THOUSAND_NEEDLES);
        end
        if (burst == 1) then
            mob:setLocalVar("1000", 0);
            mob:setTP(0);
        else
            mob:setLocalVar("1000", burst - 1);
        end
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
