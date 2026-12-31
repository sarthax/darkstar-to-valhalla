-----------------------------------
-- Area: Rolanberry Fields [S]
--    NM: Delicieuse_Delphine
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:addListener("WEAPONSKILL_STATE_EXIT", "WOTG_REPEAT", function(mobArg, skillId)
        local left = mobArg:getLocalVar("repeat");
        if (mobArg:getLocalVar("chain") == 0) then
            mobArg:setLocalVar("chain", 1);
            left = 2;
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
    mob:setMod(MOD_DOUBLE_ATTACK, 5);
    mob:setMod(MOD_TRIPLE_ATTACK, 50);
    mob:setMod(MOD_MOVE, 18);
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 50, EFFECT_PARALYSIS, ELE_ICE, SUBEFFECT_PARALYSIS, 20, 0, 30);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
