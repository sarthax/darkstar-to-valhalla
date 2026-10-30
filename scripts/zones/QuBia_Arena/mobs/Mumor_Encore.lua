-----------------------------------
-- Area: Qu'Bia Arena
--  Ally: Mumor (Mumor's Encore). Fights for the players; when Ullegore enters phase 3 she is scripted to die,
-- after casting Shining Epilogue (mobskill 3872). Driven by Ullegore's "phase3At" localvar, no entity:timer closures.
-----------------------------------
require("scripts/globals/status");

local ELVAAN = 17621561
local EPILOGUE = 3872
local DEATH_DELAY = 15 -- seconds after phase 3 start (capture: EVI 17:48:21 -> Epilogue 17:49:28, tuning placeholder)

function onMobSpawn(mob)
    mob:setMod(MOD_REFRESH, 50)
    mob:setMod(MOD_CONSERVE_MP, 50)
    mob:setLocalVar("epilogue", 0)
end;

function onMobFight(mob, target)
    local ull = GetMobByID(ELVAAN)
    if (ull == nil or ull:getLocalVar("phase3") ~= 1 or mob:getLocalVar("epilogue") == 1) then
        return
    end
    if (ull:getBattleTime() - ull:getLocalVar("phase3At") >= DEATH_DELAY) then
        mob:setLocalVar("epilogue", 1)
        mob:useMobAbility(EPILOGUE)
        mob:setHP(0) -- scripted, unavoidable death
    end
end;
