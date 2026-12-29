-----------------------------------
-- Area: Yuhtunga Jungle
--   NM: Meww the Turtlerider
-- Ported from LSB ee1f794; regime retained
-- SQL: pool 2647 cmbDmgMult 150 (exclusive). Existing mob_pool_mods MOD_DMG -50 kept.
-- Skipped: rotz_bodyguarded_nm mixin, UDMG* (covered by pool_mod 160=-50)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/fieldsofvalor");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMod(MOD_REGEN, 15);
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
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    checkRegime(player, mob, 127, 1);
end;
