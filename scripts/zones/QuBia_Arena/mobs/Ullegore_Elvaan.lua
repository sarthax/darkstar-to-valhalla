-----------------------------------
-- Area: Qu'Bia Arena
--  NM:  Ullegore (Elvaan form) -- Mumor's Encore phase 2/3, win requirement
-- Phase 3 trigger: HP <= PHASE3_HP_PCT (DERIVED from capture 473 timing: P3 opener ~2 min into a ~6.4 min form -> ~66%).
-- Opener = Eternal Vana Dullness (mobskill 4114), a few seconds after Mumor's failed Eternal Vana Illusion;
-- her scripted death follows (see Mumor_Encore.lua).
-- Sleep/Gloom/HP-1 effects live in mobskills/eternal_vana_dullness.lua. Aura numbers are PLACEHOLDERS.
-----------------------------------
require("scripts/globals/status");
require("scripts/zones/QuBia_Arena/TextIDs");

local PHASE3_HP_PCT = 66
local EVD = 4114
local EVD_DELAY = 5 -- seconds: let Mumor's Illusion go first

function onMobSpawn(mob)
    mob:setLocalVar("phase3", 0)
    mob:setLocalVar("evd", 0)
    mob:setLocalVar("greeted", 0)
    mob:setLocalVar("farewell", 0)
    mob:setMobMod(MOBMOD_HP_STANDBACK, 0) -- black mage job would hold position
end;

function onMobEngaged(mob, target)
    if (mob:getLocalVar("greeted") == 0) then
        mob:setLocalVar("greeted", 1)
        mob:messageText(mob, ENCORE_ULL_THE_FUN, true)
        mob:messageText(mob, ENCORE_ULL_I_NEED_MORE, true)
    end
end;

function onMobFight(mob, target)
    if (mob:getLocalVar("phase3") == 0 and mob:getHPP() <= PHASE3_HP_PCT) then
        mob:setLocalVar("phase3", 1)
        mob:setLocalVar("phase3At", mob:getBattleTime())
        -- permanent aura: big magic accuracy / attack (placeholder values)
        mob:addMod(MOD_MACC, 100)
        mob:addMod(MOD_MATT, 50)
    elseif (mob:getLocalVar("phase3") == 1 and mob:getLocalVar("evd") == 0
        and mob:getBattleTime() - mob:getLocalVar("phase3At") >= EVD_DELAY) then
        mob:setLocalVar("evd", 1)
        mob:useMobAbility(EVD)
    end
end;

function onMobDeath(mob, player, isKiller)
    if (mob:getLocalVar("farewell") == 0) then -- called once per party member
        mob:setLocalVar("farewell", 1)
        mob:messageText(mob, ENCORE_ULL_UNGH, true)
        mob:messageText(mob, ENCORE_ULL_TRUE_FUN, true)
    end
end;
