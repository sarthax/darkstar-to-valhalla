-----------------------------------
-- Area: Castle Zvahl Baileys
--   NM: Marquis Andrealphus
-- Ported from LSB ee1f794 scripts/zones/Castle_Zvahl_Baileys/mobs/Marquis_Andrealphus.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, spell-choose, Substitute TextID (needs Claude lookup)
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP, BIND, BLIND, PETRIFY, GRAVITY, SLOW, STUN, SILENCE, POISON, ELEGY, PLAGUE, TERROR
    -- No DSP IMMUNITY bit for: PETRIFY, PLAGUE, TERROR
    -- SQL immunity fill only if pool currently 0 (desired mask 991)

    -- LSB: HASTE_ABILITY while Blood Weapon is active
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
    -- LSB: Blood Weapon at 70% HP, 180s cooldown
    JobSpecialMix.config(mob, {
        specials = {
            { id = 695, cooldown = 180, hpp = 70 } -- blood_weapon
        }
    });
    mob:setMod(MOD_HASTE_ABILITY, 0);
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
    -- TODO(DSP): LSB Substitute at 80%/40% HP + zone TextID — needs Claude TextID lookup
end;

-- LSB also has spell/skill-choose tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: despawn Demon Banneret/Secretary adds at mobId+1..+4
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
