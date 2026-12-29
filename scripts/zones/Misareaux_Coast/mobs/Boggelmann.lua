-----------------------------------
-- Area: Misareaux Coast
--  Mob: Boggelmann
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
    local players = player:getAlliance();
    for _, member in ipairs(players) do
        if (member ~= nil
            and member:getCurrentMission(COP) == CALM_BEFORE_THE_STORM
            and member:getVar("COP_Boggelmann_KILL") == 0) then
            member:setVar("COP_Boggelmann_KILL",1);
        end
    end
end;
