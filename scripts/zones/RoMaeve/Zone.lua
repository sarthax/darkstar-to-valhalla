-----------------------------------
--
-- Zone: RoMaeve (122)
--
-----------------------------------
package.loaded["scripts/zones/RoMaeve/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/npc_util");
require("scripts/zones/RoMaeve/TextIDs");
require("scripts/globals/zone");

-- Bastok 7-1 Final Image qm2 roam positions (LSB RoMaeve IDs BASTOK_7_1_QM_POS)
local BASTOK_7_1_QM = 17277207;
local BASTOK_7_1_QM_POS =
{
    {  162.000, -8.000,   21.000 }, -- L-7
    {  160.000, -6.000, -110.000 }, -- L-10
    {  105.000, -4.000, -112.000 }, -- K-11
    {  126.000, -3.000,  -75.000 }, -- K-10
    {   60.000, -6.000,    2.000 }, -- I-8/J-8
    {  -48.000, -4.000,  -32.000 }, -- G-9
    { -109.000, -4.000, -114.000 }, -- E-11
    { -137.000,  1.000,  -90.000 }, -- E-10
    { -105.000, -3.000,  -36.000 }, -- E-9
    { -160.000, -6.000, -107.000 }, -- D-10
};

local function moveBastok71QM(allowCurrent)
    local qm = GetNPCByID(BASTOK_7_1_QM);
    if (qm == nil) then
        return;
    end
    local newPosition = npcUtil.pickNewPosition(BASTOK_7_1_QM, BASTOK_7_1_QM_POS, allowCurrent);
    qm:hideNPC(1);
    qm:setPos(newPosition.x, newPosition.y, newPosition.z);
end;

-----------------------------------
-- onInitialize
-----------------------------------

function onInitialize(zone)
    require("scripts/globals/mog_tablets");
    MOG_TABLET.onZoneInitialize(zone);
    -- Place Bastok 7-1 ??? at a random valid spot (LSB handleBastokQM onInitialize)
    moveBastok71QM(true);
end;

-----------------------------------
-- onConquestUpdate
-----------------------------------

function onConquestUpdate(zone, updatetype)
    local players = zone:getPlayers();

    for name, player in pairs(players) do
        conquestUpdate(zone, player, updatetype, CONQUEST_BASE);
    end
end;

-----------------------------------
-- onZoneIn
-----------------------------------

function onZoneIn(player,prevZone)
    require("scripts/globals/mog_tablets");
    MOG_TABLET.onZoneIn(player);
    local cs = -1;
    if ((player:getXPos() == 0) and (player:getYPos() == 0) and (player:getZPos() == 0)) then
        player:setPos(-0.008,-33.595,123.478,62);
    end
    if (player:getCurrentMission(WINDURST) == VAIN and player:getVar("MissionStatus") ==1) then
        cs = 0x0003; -- doll telling "you're in the right area"
    end
    return cs;
end;

-----------------------------------
-- onRegionEnter
-----------------------------------

function onRegionEnter(player,region)
end;

-----------------------------------
-- onGameDay
-----------------------------------

function onGameDay()

    -- Full moon + "clear" weather stuff (actually "sunshine" weather, widespread misconception since Ro'Maeve does not have "clear" weather ever)
    local Moongate_Offset = 17277195; -- _3e0 in npc_list
    local hour = VanadielHour();

    if (IsMoonFull() == true and GetNPCByID(Moongate_Offset):getWeather() == WEATHER_SUNSHINE) then
        GetNPCByID(Moongate_Offset):openDoor(432); -- 3 game hours worth of seconds
        GetNPCByID(Moongate_Offset+1):openDoor(432);
        GetNPCByID(Moongate_Offset+7):openDoor(432); -- visual part of Qu'Hau Spring
    end
end;

-----------------------------------
-- onGameHour
-----------------------------------

function onGameHour(zone)
    local hour = VanadielHour();
    -- LSB RoMaeve handleBastokQM: move qm2 at 0/6/12/18
    if (hour == 0 or hour == 6 or hour == 12 or hour == 18) then
        moveBastok71QM(false);
    end
end;

-----------------------------------
-- onZoneWeatherChange
-----------------------------------

function onZoneWeatherChange(weather)

    local Moongate_Offset = 17277195;

    if (weather ~= WEATHER_SUNSHINE and GetNPCByID(Moongate_Offset):getAnimation() ~= 9) then -- return to inactive state
        GetNPCByID(Moongate_Offset):setAnimation(9);
        GetNPCByID(Moongate_Offset+1):setAnimation(9);
        GetNPCByID(Moongate_Offset+7):setAnimation(9);
    elseif (weather == WEATHER_SUNSHINE and IsMoonFull() == true and VanadielHour() < 3) then -- reactivate things for the remainder of the time until 3AM
        local moonMinRemaining = math.floor(432 * (180 - VanadielHour() * 60 + VanadielMinute())/180) -- 180 minutes (ie 3AM) subtract the time that has passed since midnight
        GetNPCByID(Moongate_Offset):openDoor(moonMinRemaining);
        GetNPCByID(Moongate_Offset+1):openDoor(moonMinRemaining);
        GetNPCByID(Moongate_Offset+7):openDoor(moonMinRemaining);
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    --printf("CSID: %u",csid);
    --printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    --printf("CSID: %u",csid);
    --printf("RESULT: %u",option);
end;