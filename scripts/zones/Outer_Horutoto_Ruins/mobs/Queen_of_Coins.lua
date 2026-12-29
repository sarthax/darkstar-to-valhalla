-----------------------------------
-- Area: Outer Horutoto Ruins
--  MOB: Queen of Coins
-----------------------------------

require("scripts/globals/status");
require("scripts/globals/missions");

-- mob_spawn_points: 17572201 = Queen of Swords, 17572202 = Queen of Coins
local QUEEN_OF_SWORDS = 17572201;

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_MAIN_2HOUR, 1);
end

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- Advance only when Queen of Swords is also down (LSB 8_2_The_Jester_Whod_be_King)
    if (player:getCurrentMission(WINDURST) == THE_JESTER_WHO_D_BE_KING
        and player:getVar("MissionStatus") == 4) then
        local action = GetMobAction(QUEEN_OF_SWORDS);
        if (action == 0 or (action >= 21 and action <= 23)) then
            player:setVar("MissionStatus",5);
        end
    end
end;
