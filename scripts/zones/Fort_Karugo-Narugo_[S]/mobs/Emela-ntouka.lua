-----------------------------------
--  NM: Emela-ntouka
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobInitialize(mob)
    mob:addListener("WEAPONSKILL_STATE_EXIT", "WOTG_REPEAT", function(mobArg, skillId)
        local left = mobArg:getLocalVar("repeat");
        if (mobArg:getLocalVar("chain") == 0) then
            mobArg:setLocalVar("chain", 1);
            left = 1;
        end
        if (left > 0) then
            mobArg:setLocalVar("repeat", left - 1);
            mobArg:useMobAbility(skillId);
        else
            mobArg:setLocalVar("chain", 0);
        end
    end);
end;

function onMobSpawn(mob)
    mob:setMod(MOD_REGAIN, 200);
    mob:setMod(MOD_TRIPLE_ATTACK, 25);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(10800, 14400));
end;
