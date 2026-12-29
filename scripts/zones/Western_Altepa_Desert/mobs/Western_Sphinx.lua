-----------------------------------
-- Area: Western Altepa Desert
--  MOB: Western Sphinx
-----------------------------------

require("scripts/globals/missions");

local EASTERN_SPHINX = 17289654;
local WESTERN_SPHINX = 17289655;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)

    if (player:getCurrentMission(BASTOK) == RETURN_OF_THE_TALEKEEPER and player:getVar("MissionStatus") == 2) then
        local action = GetMobAction(EASTERN_SPHINX);
        -- Require both sphinxes down before moonpebble credit (LSB 6_1_Return_of_the_Talekeeper)
        if (action == 0 or (action >= 21 and action <= 23)) then
            player:setVar("Mission6-1MobKilled",1);
        end
    end

end;
