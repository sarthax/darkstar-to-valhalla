-----------------------------------
-- Area: Castle Zvahl Baileys
--   NM: Marquis Andrealphus
-- Ported from LSB ee1f794: Blood Weapon JobSpecialMix; Substitute at 80%/40% HP
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

local SUBSTITUTE = 307; -- sql/mob_skills.sql skill 307 (enabled; LSB ee1f794)

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:addListener("EFFECT_GAIN", "MARQUIS_BLOOD_WEAPON_GAIN", function(mobArg, effect)
        if (effect:getType() == EFFECT_BLOOD_WEAPON) then
            mobArg:setMod(MOD_HASTE_ABILITY, 2500);
        end
    end);
    mob:addListener("EFFECT_LOSE", "MARQUIS_BLOOD_WEAPON_LOSE", function(mobArg, effect)
        if (effect:getType() == EFFECT_BLOOD_WEAPON) then
            mobArg:setMod(MOD_HASTE_ABILITY, 0);
        end
    end);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    JobSpecialMix.config(mob, {
        specials = {
            { id = 695, cooldown = 180, hpp = 70 } -- blood_weapon
        }
    });
    mob:setMod(MOD_HASTE_ABILITY, 0);
    mob:setLocalVar("castEscape", 0);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    JobSpecialMix.onEngage(mob);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    JobSpecialMix.onFight(mob, target);
    local hpp = mob:getHPP();
    local escapePlayer = mob:getLocalVar("castEscape");
    if (hpp <= 40 and escapePlayer < 2) then
        mob:setLocalVar("castEscape", 2);
        mob:useMobAbility(SUBSTITUTE);
    elseif (hpp <= 80 and escapePlayer == 0) then
        mob:setLocalVar("castEscape", 1);
        mob:useMobAbility(SUBSTITUTE);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    local mobId = mob:getID();
    for i = mobId + 1, mobId + 4 do
        if (GetMobAction(i) ~= ACTION_NONE) then
            DespawnMob(i);
        end
    end
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    local mobId = mob:getID();
    for i = mobId + 1, mobId + 4 do
        if (GetMobAction(i) ~= ACTION_NONE) then
            DespawnMob(i);
        end
    end
end;
