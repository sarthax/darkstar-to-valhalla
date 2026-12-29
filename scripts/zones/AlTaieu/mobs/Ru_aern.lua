-----------------------------------
-- Area: Al'Taieu
--  MOB: Ru_aern
-----------------------------------

require("scripts/globals/missions");

local function creditKill(member, varName)
    if (member ~= nil
        and member:getCurrentMission(COP) == GARDEN_OF_ANTIQUITY
        and member:getVar("PromathiaStatus") == 2) then
        member:setVar(varName, 1);

        if (member:getVar("Ru_aern_1-1KILL") == 1 and member:getVar("Ru_aern_1-2KILL") == 1 and member:getVar("Ru_aern_1-3KILL") == 1) then
            member:setVar("[SEA][AlTieu]SouthTower",1);
            clearTowerVars(member, 1);
        end
        if (member:getVar("Ru_aern_2-1KILL") == 1 and member:getVar("Ru_aern_2-2KILL") == 1 and member:getVar("Ru_aern_2-3KILL") == 1) then
            member:setVar("[SEA][AlTieu]WestTower",1);
            clearTowerVars(member, 2);
        end
        if (member:getVar("Ru_aern_3-1KILL") == 1 and member:getVar("Ru_aern_3-2KILL") == 1 and member:getVar("Ru_aern_3-3KILL") == 1) then
            member:setVar("[SEA][AlTieu]EastTower",1);
            clearTowerVars(member, 3);
        end
    end
end

-----------------------------------
-- onMobInitialize Action
-----------------------------------

function onMobInitialize(mob)
end;

-----------------------------------
-- onMobSpawn Action
-----------------------------------

function onMobSpawn(mob)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)

    local killVar = nil;
    switch (mob:getID()) : caseof
    {
        -- South Tower
        [16912829] = function (x) killVar = "Ru_aern_1-1KILL"; end,
        [16912830] = function (x) killVar = "Ru_aern_1-2KILL"; end,
        [16912831] = function (x) killVar = "Ru_aern_1-3KILL"; end,
        -- West Tower
        [16912832] = function (x) killVar = "Ru_aern_2-1KILL"; end,
        [16912833] = function (x) killVar = "Ru_aern_2-2KILL"; end,
        [16912834] = function (x) killVar = "Ru_aern_2-3KILL"; end,
        -- East Tower
        [16912835] = function (x) killVar = "Ru_aern_3-1KILL"; end,
        [16912836] = function (x) killVar = "Ru_aern_3-2KILL"; end,
        [16912837] = function (x) killVar = "Ru_aern_3-3KILL"; end,
    }

    if (killVar == nil) then
        return;
    end

    -- Credit alliance members on Garden of Antiquity (LSB 8_1_Garden_of_Antiquity)
    local players = player:getAlliance();
    for _, member in ipairs(players) do
        creditKill(member, killVar);
    end
end;

function clearTowerVars (player, towerNum)
    player:setVar("Ru_aern_"..towerNum.."-1KILL",0);
    player:setVar("Ru_aern_"..towerNum.."-2KILL",0);
    player:setVar("Ru_aern_"..towerNum.."-3KILL",0);
end
