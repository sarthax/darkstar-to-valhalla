-----------------------------------
-- Area: La Vaule [S]
-- NM:   Galarhigg (17125681 / 17125682 / 17125683)
-- WotG07 Purple, The New Black (fork #113) + LSB elemental absorbs on Vulture skills
-- Skill IDs: vulture_1..4 = 624-627 (enabled in sql/mob_skills.sql); list 1154
-----------------------------------
require("scripts/globals/status");

local VULTURE_1 = 624;
local VULTURE_2 = 625;
local VULTURE_3 = 626;
local VULTURE_4 = 627;
local FLAME_BREATH = 642;
local POISON_BREATH = 643;
local WIND_BREATH = 644;
local BODY_SLAM = 645;
local HEAVY_STOMP = 646;
local CHAOS_BLADE = 647;
local PETRO_EYES = 648;
local VOIDSONG = 649;
local THORNSONG = 650;
local LODESONG = 651;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
end;

-----------------------------------
-- onMobWeaponSkill
-----------------------------------

function onMobWeaponSkill(target, mob, skill)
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
    elseif (id == VULTURE_4) then
        -- LSB: random dragon follow-up, no absorb
        local follow = { BODY_SLAM, HEAVY_STOMP, CHAOS_BLADE, PETRO_EYES, VOIDSONG, THORNSONG, LODESONG };
        mob:useMobAbility(follow[math.random(1, #follow)]);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- Win handled by BCNM battlefield condition (bcnm_battlefield 2721)
end;
