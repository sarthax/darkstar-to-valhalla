-----------------------------------
-- Area: Carpenters' Landing
--  MOB: Cryptonberry_Assassin
-----------------------------------

require("scripts/globals/missions");

-----------------------------------
-- onMobSpawn Action
-----------------------------------

function onMobSpawn(mob)
end;

-----------------------------------
-- onMobFight Action
-----------------------------------

function onMobFight(mob,target)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)

    local mobID = mob:getID();
    local killVar = nil;

    switch (mobID) : caseof
    {
        [16785711] = function (x) killVar = "Cryptonberry_Assassins-1_KILL"; end,
        [16785712] = function (x) killVar = "Cryptonberry_Assassins-2_KILL"; end,
        [16785713] = function (x) killVar = "Cryptonberry_Assassins-3_KILL"; end,
    }

    if (killVar == nil) then
        return;
    end

    local players = player:getAlliance();
    for _, member in ipairs(players) do
        if (member ~= nil
            and member:getCurrentMission(COP) == CALM_BEFORE_THE_STORM
            and member:getVar("Cryptonberry_Executor_KILL") ~= 2
            and member:getVar(killVar) == 0) then
            member:setVar(killVar, 1);
        end
    end
end;
