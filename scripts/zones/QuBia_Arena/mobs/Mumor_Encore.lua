-----------------------------------
-- Area: Qu'Bia Arena
--  Ally: Mumor (Mumor's Encore). Joins once an Ullegore form is engaged. When Ullegore enters phase 3 she
-- tries Eternal Vana Illusion (it fails), later casts Shining Epilogue and falls (scripted).
-- Driven by Ullegore's "phase3At" localvar, no entity:timer closures.
-----------------------------------
require("scripts/globals/status");
require("scripts/zones/QuBia_Arena/TextIDs");

local CORSE = 17621560
local ELVAAN = 17621561
local ILLUSION = 4108
local EPILOGUE = 4110
local FEVER = 4109
local EPILOGUE_DELAY = 15 -- seconds after phase 3 start (tuning placeholder; capture 473 had ~67s)
local REACT_DELAY = 4     -- seconds after phase 3 start: reaction to the failed Illusion
local FALL_AFTER = 2      -- seconds after Shining Epilogue lands
local FALL_TIMEOUT = 20   -- fall anyway if the Epilogue never fired

local function say(mob, textid)
    mob:messageText(mob, textid, true)
end

-- runs the line(s) once per spawn
local function once(mob, key)
    if (mob:getLocalVar(key) == 1) then
        return false
    end
    mob:setLocalVar(key, 1)
    return true
end

-- her lines for the fight start and the change of form
local function banter(mob)
    local corse = GetMobByID(CORSE)
    local elvaan = GetMobByID(ELVAAN)
    if (corse ~= nil and corse:isSpawned() and corse:isEngaged() and once(mob, "saidStart")) then
        say(mob, ENCORE_MUMOR_FROWN)
    end
    if (elvaan ~= nil and elvaan:isSpawned()) then
        if (once(mob, "saidLaugh")) then
            say(mob, ENCORE_MUMOR_THAT_LAUGH)
        end
        if (elvaan:isEngaged() and once(mob, "saidFever")) then
            say(mob, ENCORE_MUMOR_NOT_A_THING)
            say(mob, ENCORE_MUMOR_TAUGHT_YOU)
            say(mob, ENCORE_MUMOR_FEVER)
            mob:useMobAbility(FEVER)
        end
    end
end

local function phaseThree(mob)
    local ull = GetMobByID(ELVAAN)
    if (ull == nil or ull:getLocalVar("phase3") ~= 1 or mob:getHP() == 0) then
        return
    end
    if (mob:getLocalVar("illusion") == 0) then
        mob:setLocalVar("illusion", 1)
        say(mob, ENCORE_MUMOR_END_THIS)
        say(mob, ENCORE_MUMOR_ILLUSION)
        mob:useMobAbility(ILLUSION)
        return
    end
    -- his answer, once the Illusion has had time to land
    if (ull:getBattleTime() - ull:getLocalVar("phase3At") >= REACT_DELAY and once(mob, "saidNoEffect")) then
        ull:messageText(ull, ENCORE_ULL_GWAHAHA, true)
        ull:messageText(ull, ENCORE_ULL_MORE, true)
        say(mob, ENCORE_MUMOR_NO_EFFECT)
    end
    if (mob:getLocalVar("epilogueAt") == 0) then
        if (ull:getBattleTime() - ull:getLocalVar("phase3At") >= EPILOGUE_DELAY) then
            mob:setLocalVar("epilogueAt", os.time())
            say(mob, ENCORE_MUMOR_NOT_SURE)
            say(mob, ENCORE_MUMOR_ENTRUSTING)
            say(mob, ENCORE_MUMOR_EPILOGUE)
            mob:useMobAbility(EPILOGUE)
        end
    else
        local done = mob:getLocalVar("epilogueDone")
        if ((done > 0 and os.time() - done >= FALL_AFTER) or os.time() - mob:getLocalVar("epilogueAt") >= FALL_TIMEOUT) then
            say(mob, ENCORE_MUMOR_SHARED)
            ull:messageText(ull, ENCORE_ULL_ENJOY, true)
            mob:setHP(0) -- scripted, unavoidable death
        end
    end
end

function onMobSpawn(mob)
    mob:setMod(MOD_REFRESH, 50)
    mob:setMod(MOD_CONSERVE_MP, 50)
    mob:setLocalVar("illusion", 0)
    mob:setLocalVar("epilogueAt", 0)
    mob:setLocalVar("epilogueDone", 0)
    for _, key in ipairs({"saidStart", "saidLaugh", "saidFever", "saidNoEffect"}) do
        mob:setLocalVar(key, 0)
    end
end;

-- allies do not aggro on their own
function onMobRoam(mob)
    for _, id in ipairs({CORSE, ELVAAN}) do
        local enemy = GetMobByID(id)
        if (enemy ~= nil and enemy:isSpawned() and enemy:isEngaged()) then
            mob:addEnmity(enemy, 0, 1)
            break
        end
    end
    banter(mob)
    phaseThree(mob)
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobFight(mob, target)
    banter(mob)
    phaseThree(mob)
end;
