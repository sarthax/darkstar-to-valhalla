-----------------------------------
--  NM: Tikbalang
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobSpawn(mob)
    mob:SetMagicCastingEnabled(false);
end;

function onMobDeath(mob, player, isKiller)
end;
