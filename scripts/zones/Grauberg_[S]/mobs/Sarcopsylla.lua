-----------------------------------
-- Area: Grauberg [S]
--   NM: Sarcopsylla
-- Ported from LSB ee1f794 scripts/zones/Grauberg_[S]/mobs/Sarcopsylla.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");
mixins = { require("scripts/mixins/families/chigoe") }

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_TRIPLE_ATTACK, 100);
    -- LSB immunities: GRAVITY, BIND, SILENCE, LIGHT_SLEEP, DARK_SLEEP, PETRIFY
    -- No DSP IMMUNITY bit for: PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 23)
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
