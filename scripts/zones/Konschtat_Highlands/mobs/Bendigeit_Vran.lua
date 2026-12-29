-----------------------------------
-- Area: Konschtat Highlands
--   NM: Bendigeit Vran
-- Ported from LSB ee1f794 scripts/zones/Konschtat_Highlands/mobs/Bendigeit_Vran.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/weather");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- (no convertible init mods beyond SQL immunities)
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    -- LSB: night + new moon only (VanadielHour / NEW_MOON)
    local hour = VanadielHour();
    local moon = VanadielMoonPhase(); -- 0-100; new moon ~= low phase
    if ((hour >= 5 and hour < 17) or moon > 5) then
        DespawnMob(mob:getID());
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setLocalVar("cooldown", os.time() + (144 * 13)); -- 13 vanadiel hours
end;
