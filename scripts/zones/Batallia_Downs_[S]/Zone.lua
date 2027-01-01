-----------------------------------
--
-- Zone: Batallia_Downs_[S] (84)
--
-----------------------------------
package.loaded["scripts/zones/Batallia_Downs_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/zones/Batallia_Downs_[S]/TextIDs");
require("scripts/globals/voidwalker");

-- Rampart gates, opened for a mounted player. Region id = index.
local rampartGates =
{
    [1] = 17122109,
    [2] = 17122110,
    [3] = 17122111,
    [4] = 17122112,
    [5] = 17122113,
};

-----------------------------------
-- onInitialize
-----------------------------------

function onInitialize(zone)
    zone:registerRegion(1, 321, 15, -194, 0, 0, 0);
    zone:registerRegion(2, 327, 15, -118, 0, 0, 0);
    zone:registerRegion(3, 156, 15, 100, 0, 0, 0);
    zone:registerRegion(4, -2, 15, 225, 0, 0, 0);
    zone:registerRegion(5, 0, 15, -170, 0, 0, 0);
    voidwalker.zoneOnInit(zone);
end;

-----------------------------------
-- onZoneIn
-----------------------------------

function onZoneIn(player,prevZone)
    local cs = -1;
    if ((player:getXPos() == 0) and (player:getYPos() == 0) and (player:getZPos() == 0)) then
        player:setPos(-500.451,-39.71,504.894,39);
    end
    return cs;
end;

-----------------------------------
-- onRegionEnter
-----------------------------------

function onRegionEnter(player,region)
    local gate = rampartGates[region:GetRegionID()];
    if (gate and player:hasStatusEffect(EFFECT_MOUNTED)) then
        GetNPCByID(gate):openDoor(9);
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
