-----------------------------------
--
-- Zone: Rolanberry_Fields_[S] (91)
--
-----------------------------------
package.loaded["scripts/zones/Rolanberry_Fields_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/zones/Rolanberry_Fields_[S]/TextIDs");
require("scripts/globals/voidwalker");

-- Rampart gates, opened for a mounted player. Region id = index.
local rampartGates =
{
    [1] = 17150726,
    [2] = 17150730,
    [3] = 17150731,
    [4] = 17150732,
    [5] = 17150733,
};

-----------------------------------
-- onInitialize
-----------------------------------

function onInitialize(zone)
    zone:registerRegion(1, 188, 15, 435, 0, 0, 0);
    zone:registerRegion(2, -43, 15, 335, 0, 0, 0);
    zone:registerRegion(3, 1, 15, 240, 0, 0, 0);
    zone:registerRegion(4, 226, 15, 287, 0, 0, 0);
    zone:registerRegion(5, 460, 15, -80, 0, 0, 0);
    voidwalker.zoneOnInit(zone);
end;

-----------------------------------
-- onZoneIn
-----------------------------------

function onZoneIn(player,prevZone)
    local cs = -1;
    if (player:getXPos() == 0 and player:getYPos() == 0 and player:getZPos() == 0) then
        player:setPos(-376.179,-30.387,-776.159,220);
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
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;