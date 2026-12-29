-----------------------------------
-- Area: Quicksand Caves
--  MOB: Valor
-- Coming of Age (San dOria Mission 8-1)
-----------------------------------

require("scripts/globals/missions");

local HONOR = 17629185;
local VALOR = 17629186;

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
-- onMobDeath Action
-----------------------------------

function onMobDeath(mob, player, isKiller)

    if (player:getCurrentMission(SANDORIA) == COMING_OF_AGE and player:getVar("MissionStatus") == 2) then
        local action = GetMobAction(HONOR);
        -- Advance only when Honor is also down (LSB 8_1_Coming_of_Age)
        if (action == 0 or (action >= 21 and action <= 23)) then
            player:setVar("MissionStatus",3);
        end
    end

end;
