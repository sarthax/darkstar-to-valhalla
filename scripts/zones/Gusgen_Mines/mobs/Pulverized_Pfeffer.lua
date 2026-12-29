-----------------------------------
-- Area: Gusgen Mines
--   NM: Pulverized Pfeffer
-- Ported from LSB ee1f794 scripts/zones/Gusgen_Mines/mobs/Pulverized_Pfeffer.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/weather");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 15);
    -- LSB immunities: PARALYZE
    -- SQL immunity fill only if pool currently 0 (desired mask 32)
end;

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    -- LSB: only stays up at NEW_DAY / MIDNIGHT
    local totd = VanadielTOTD();
    if (totd ~= TIME_NEW_DAY and totd ~= TIME_MIDNIGHT) then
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
