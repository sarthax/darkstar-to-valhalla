-----------------------------------
-- Area: Waughroon Shrine
--  MOB: Princess Jelly
-- BCNM: Royal Jelly
-- Mirrors LandSandBoat scripts/zones/Waughroon_Shrine/mobs/Princess_Jelly.lua
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
-----------------------------------

local QUEEN_JELLY_BASE = 17367173;

local battlefieldCenters =
{
    [1] = { -177.5,  60, -142 },
    [2] = {   22.5,   0,   18 },
    [3] = {  222.5, -60,  138 },
};

local oppositeElement =
{
    [1] = 6, -- FIRE -> WATER
    [2] = 1, -- ICE -> FIRE
    [3] = 2, -- WIND -> ICE
    [4] = 3, -- EARTH -> WIND
    [5] = 4, -- THUNDER -> EARTH
    [6] = 5, -- WATER -> THUNDER
    [7] = 8, -- LIGHT -> DARK
    [8] = 7, -- DARK -> LIGHT
};

local resMod =
{
    [1] = MOD_FIRERES,
    [2] = MOD_ICERES,
    [3] = MOD_WINDRES,
    [4] = MOD_EARTHRES,
    [5] = MOD_THUNDERRES,
    [6] = MOD_WATERRES,
    [7] = MOD_LIGHTRES,
    [8] = MOD_DARKRES,
};

local absorbMod =
{
    [1] = MOD_FIRE_ABSORB,
    [2] = MOD_ICE_ABSORB,
    [3] = MOD_WIND_ABSORB,
    [4] = MOD_EARTH_ABSORB,
    [5] = MOD_LTNG_ABSORB,
    [6] = MOD_WATER_ABSORB,
    [7] = MOD_LIGHT_ABSORB,
    [8] = MOD_DARK_ABSORB,
};

local function getQueenForArea(area)
    return GetMobByID(QUEEN_JELLY_BASE + (area - 1) * 10);
end

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_MAGIC_COOL, 40);
end;

function onMobSpawn(mob)
    mob:speed(2); -- ~5% of normal movement speed (BASE_SPEED 40 * 0.05)
    mob:setMod(MOD_REGEN, 3);
    mob:setMod(MOD_SLEEPRES, 100);
    mob:setMod(MOD_LULLABYRES, 100);

    local battlefield = mob:getBattlefield();
    if (battlefield == nil) then
        return;
    end
    local area = battlefield:getBattlefieldNumber();
    local queen = getQueenForArea(area);
    if (queen == nil) then
        return;
    end

    mob:setLocalVar("reachedCenter", 0);
    queen:setLocalVar("jelliesInCenter", 0);
    queen:setLocalVar("jelliesAlive", 8);
    queen:setLocalVar("queenSpawned", 0);

    local bitmask = queen:getLocalVar("elementChosen");
    if (bitmask >= 255) then
        bitmask = 0;
    end
    local available = {};
    for el = 1, 8 do
        local bitVal = math.pow(2, el - 1);
        if (math.floor(bitmask / bitVal) % 2 == 0) then
            table.insert(available, el);
        end
    end
    if (#available == 0) then
        available = { 1 };
    end
    local chosen = available[math.random(1, #available)];
    bitmask = bitmask + math.pow(2, chosen - 1);
    queen:setLocalVar("elementChosen", bitmask);

    mob:setLocalVar("mobElement", chosen);
    mob:addMod(resMod[chosen], 250);
    mob:addMod(resMod[oppositeElement[chosen]], -250);
    mob:addMod(absorbMod[chosen], 100);
end;

local function getDistanceFromCenter(area, mob)
    local pos = mob:getPos();
    local c = battlefieldCenters[area];
    local dx = pos.x - c[1];
    local dy = pos.y - c[2];
    local dz = pos.z - c[3];
    return math.sqrt(dx * dx + dy * dy + dz * dz);
end

function onMobFight(mob, target)
    local battlefield = mob:getBattlefield();
    if (battlefield == nil) then
        return;
    end
    local area = battlefield:getBattlefieldNumber();
    local center = battlefieldCenters[area];
    local queen = getQueenForArea(area);
    if (center == nil or queen == nil) then
        return;
    end

    if (not mob:isFollowingPath()) then
        mob:pathThrough(center, 0);
    end

    local jelliesInCenter = queen:getLocalVar("jelliesInCenter");
    local jelliesAlive = queen:getLocalVar("jelliesAlive");

    if (getDistanceFromCenter(area, mob) <= 0.2 and mob:getLocalVar("reachedCenter") == 0) then
        mob:setMod(MOD_UDMGPHYS, -100);
        mob:setMod(MOD_UDMGRANGE, -100);
        mob:setMod(MOD_UDMGMAGIC, -100);
        mob:setMod(MOD_UDMGBREATH, -100);
        mob:setLocalVar("reachedCenter", 1);
        jelliesInCenter = jelliesInCenter + 1;
        queen:setLocalVar("jelliesInCenter", jelliesInCenter);
    end

    if (jelliesAlive == 0 or jelliesAlive ~= jelliesInCenter) then
        return;
    end

    if (queen:getLocalVar("queenSpawned") == 0) then
        queen:setLocalVar("queenSpawned", 1);
        local queenHP = 0;
        local queenID = queen:getID();

        for i = 1, 8 do
            local pj = GetMobByID(queenID + i);
            if (pj ~= nil and pj:isAlive()) then
                queenHP = queenHP + pj:getHP();
                DespawnMob(pj:getID());
            end
        end

        SpawnMob(queenID);
        if (queenHP > 0) then
            queen:setHP(queenHP);
        end
    end
end;

function onMobDeath(mob, player, isKiller)
    if (isKiller) then
        local battlefield = mob:getBattlefield();
        if (battlefield == nil) then
            return;
        end
        local area = battlefield:getBattlefieldNumber();
        local queen = getQueenForArea(area);
        if (queen == nil) then
            return;
        end
        local jelliesAlive = queen:getLocalVar("jelliesAlive") - 1;
        queen:setLocalVar("jelliesAlive", jelliesAlive);
        if (jelliesAlive <= 0 and queen:getLocalVar("queenSpawned") == 0) then
            queen:setLocalVar("elementChosen", 0);
            battlefield:win();
        end
    end
end;
