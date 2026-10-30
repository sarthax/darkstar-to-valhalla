-----------------------------------
-- Area: Qu'Bia Arena
--  NM:  Ullegore (Elvaan form) -- Mumor's Encore phase 2/3, win requirement
-- Phase 3 trigger: HP <= PHASE3_HP_PCT (DERIVED from capture 473 timing: P3 opener ~2 min into a ~6.4 min form -> ~66%).
-- Opener = Eternal Vana Dullness (mobskill 3871); Mumor's scripted death follows (see Mumor_Encore.lua).
-- Sleep/Gloom/HP-1 effects live in mobskills/eternal_vana_dullness.lua. Aura numbers are PLACEHOLDERS.
-----------------------------------
require("scripts/globals/status");

local PHASE3_HP_PCT = 66
local EVD = 3871

function onMobSpawn(mob)
    mob:setLocalVar("phase3", 0)
end;

function onMobFight(mob, target)
    if (mob:getLocalVar("phase3") == 0 and mob:getHPP() <= PHASE3_HP_PCT) then
        mob:setLocalVar("phase3", 1)
        mob:setLocalVar("phase3At", mob:getBattleTime())
        mob:useMobAbility(EVD)
        -- permanent aura: big magic accuracy / attack (placeholder values)
        mob:addMod(MOD_MACC, 100)
        mob:addMod(MOD_MATT, 50)
    end
end;

function onMobDeath(mob, player, isKiller)
end;
