-----------------------------------
-- Area: La Vaule [S]
-- NM:   Galarhigg (17125681 / 17125682 / 17125683)
-- WotG07 Purple, The New Black (fork #113) + LSB elemental absorbs on Vulture skills
-- Skill IDs: vulture_1..4 = 624-627 (sql/mob_skills.sql); breaths 642/643/644
-----------------------------------
require("scripts/globals/status");

local VULTURE_1 = 624;
local VULTURE_2 = 625;
local VULTURE_3 = 626;
local VULTURE_4 = 627;
local FLAME_BREATH = 642;
local POISON_BREATH = 643;
local WIND_BREATH = 644;
<<<<<<< HEAD

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
end;

-----------------------------------
-- onMobWeaponSkill
-----------------------------------

function onMobWeaponSkill(mob, target, skill)
    local id = skill:getID();

    if (id == VULTURE_1 or id == VULTURE_2 or id == VULTURE_3) then
        mob:delMod(MOD_FIRE_ABSORB, 100);
        mob:delMod(MOD_WATER_ABSORB, 100);
        mob:delMod(MOD_WIND_ABSORB, 100);
    end

    if (id == VULTURE_1) then
        mob:setMod(MOD_FIRE_ABSORB, 100);
        mob:useMobAbility(FLAME_BREATH);
    elseif (id == VULTURE_2) then
        mob:setMod(MOD_WATER_ABSORB, 100);
        mob:useMobAbility(POISON_BREATH);
    elseif (id == VULTURE_3) then
        mob:setMod(MOD_WIND_ABSORB, 100);
        mob:useMobAbility(WIND_BREATH);
    end
=======

function onMobSpawn(mob)
>>>>>>> f7acfba1bc (fix(nms): nm-scripts-8 kickback — renames, AE, Ghelsba, Galarhigg)
end;

function onMobWeaponSkill(mob, target, skill)
    local id = skill:getID();

    if (id == VULTURE_1 or id == VULTURE_2 or id == VULTURE_3) then
        mob:delMod(MOD_FIRE_ABSORB, 100);
        mob:delMod(MOD_WATER_ABSORB, 100);
        mob:delMod(MOD_WIND_ABSORB, 100);
    end

    if (id == VULTURE_1) then
        mob:setMod(MOD_FIRE_ABSORB, 100);
        mob:useMobAbility(FLAME_BREATH);
    elseif (id == VULTURE_2) then
        mob:setMod(MOD_WATER_ABSORB, 100);
        mob:useMobAbility(POISON_BREATH);
    elseif (id == VULTURE_3) then
        mob:setMod(MOD_WIND_ABSORB, 100);
        mob:useMobAbility(WIND_BREATH);
    end
end;

function onMobDeath(mob, player, isKiller)
    -- Win handled by BCNM battlefield condition (bcnm_battlefield 2721)
end;
