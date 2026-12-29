----------------------------------
-- Area: Gustav Tunnel
--  MOB: Nanoplasm
-----------------------------------
package.loaded["scripts/zones/Gustav_Tunnel/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Gustav_Tunnel/TextIDs");
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/missions");

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    if (player:getCurrentMission(BASTOK) ~= THE_SALT_OF_THE_EARTH or player:getVar("BASTOK91") ~= 2) then
        return;
    end

    local plasms = {17645801,17645802,17645803,17645804,17645805,17645806,17645807,17645808};
    local victory = true;

    for i,v in ipairs(plasms) do
        local action = GetMobAction(v);
        if not (action == 0 or (action >= 21 and action <= 23)) then
            victory = false;
            break;
        end
    end

    if (victory == true) then
        -- Credit alliance members on Bastok 9-1 (LSB 9_1_The_Salt_of_the_Earth)
        local players = player:getAlliance();
        for _, member in ipairs(players) do
            if (member ~= nil
                and member:getCurrentMission(BASTOK) == THE_SALT_OF_THE_EARTH
                and member:getVar("BASTOK91") == 2) then
                member:setVar("BASTOK91",3);
            end
        end
    end
end;
