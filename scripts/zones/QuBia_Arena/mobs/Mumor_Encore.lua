-----------------------------------
-- Area: Qu'Bia Arena
--  Ally: Mumor (Mumor's Encore). Joins once an Ullegore form is engaged. When Ullegore enters phase 3 she
-- tries Eternal Vana Illusion (it fails), later casts Shining Epilogue and falls (scripted).
-- Driven by Ullegore's "phase3At" localvar, no entity:timer closures.
-----------------------------------
require("scripts/globals/status");

local CORSE = 17621560
local ELVAAN = 17621561
local ILLUSION = 4108
local EPILOGUE = 4110
local EPILOGUE_DELAY = 15 -- seconds after phase 3 start (tuning placeholder; capture 473 had ~67s)
local FALL_AFTER = 2      -- seconds after Shining Epilogue lands
local FALL_TIMEOUT = 20   -- fall anyway if the Epilogue never fired

local function phaseThree(mob)
    local ull = GetMobByID(ELVAAN)
    if (ull == nil or ull:getLocalVar("phase3") ~= 1 or mob:getHP() == 0) then
        return
    end
    if (mob:getLocalVar("illusion") == 0) then
        mob:setLocalVar("illusion", 1)
        mob:useMobAbility(ILLUSION)
    elseif (mob:getLocalVar("epilogueAt") == 0) then
        if (ull:getBattleTime() - ull:getLocalVar("phase3At") >= EPILOGUE_DELAY) then
            mob:setLocalVar("epilogueAt", os.time())
            mob:useMobAbility(EPILOGUE)
        end
    else
        local done = mob:getLocalVar("epilogueDone")
        if ((done > 0 and os.time() - done >= FALL_AFTER) or os.time() - mob:getLocalVar("epilogueAt") >= FALL_TIMEOUT) then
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
    phaseThree(mob)
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobFight(mob, target)
    phaseThree(mob)
end;
