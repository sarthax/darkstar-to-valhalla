-----------------------------------
-- Area: Qu'Bia Arena
--  NM:  Ullegore (Elvaan form) -- Mumor's Encore phase 2/3, win requirement
-- Phase 3 trigger: HP <= PHASE3_HP_PCT (DERIVED from capture 473 timing: P3 opener ~2 min into a ~6.4 min form -> ~66%).
-- Opener = Eternal Vana Dullness (mobskill 4114), a few seconds after Mumor's failed Eternal Vana Illusion;
-- her scripted death follows (see Mumor_Encore.lua).
-- Sleep/Gloom/HP-1 effects live in mobskills/eternal_vana_dullness.lua. Aura numbers are PLACEHOLDERS.
-----------------------------------
require("scripts/globals/status");

local PHASE3_HP_PCT = 66
local EVD = 4114
local EVD_DELAY = 5 -- seconds: let Mumor's Illusion go first

function onMobSpawn(mob)
    mob:setLocalVar("phase3", 0)
    mob:setLocalVar("evd", 0)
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
end;
