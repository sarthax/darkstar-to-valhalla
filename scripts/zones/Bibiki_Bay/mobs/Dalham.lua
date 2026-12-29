-----------------------------------
-- Area: Bibiki Bay
--  MOB: Dalham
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
    -- Credit alliance on Calm Before the Storm (LSB)
    local players = player:getAlliance();
    for _, member in ipairs(players) do
        if (member ~= nil
            and member:getCurrentMission(COP) == CALM_BEFORE_THE_STORM
            and member:getVar("COP_Dalham_KILL") == 0) then
            member:setVar("COP_Dalham_KILL",1);
        end
    end
end;
