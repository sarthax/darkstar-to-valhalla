-----------------------------------
--
-- Zone: Sauromugue_Champaign_[S] (98)
--
-----------------------------------
package.loaded["scripts/zones/Sauromugue_Champaign_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/zones/Sauromugue_Champaign_[S]/TextIDs");
require("scripts/globals/voidwalker");

-- Rampart gates, opened for a mounted player. Region id = index.
local rampartGates =
{
    [1] = 17179322,
    [2] = 17179323,
    [3] = 17179324,
};

-----------------------------------
-- onInitialize
-----------------------------------

function onInitialize(zone)
    zone:registerRegion(1, -358, 15, 334, 0, 0, 0);
    zone:registerRegion(2, 39, 15, 180, 0, 0, 0);
    zone:registerRegion(3, -48, 15, -48, 0, 0, 0);
    voidwalker.zoneOnInit(zone);
end;

-----------------------------------
-- onZoneIn
-----------------------------------

function onZoneIn(player,prevZone)
    local cs = -1;
    if (player:getXPos() == 0 and player:getYPos() == 0 and player:getZPos() == 0) then
        player:setPos(-104,-25.36,-410,195);
    end
    if (prevZone == 91 and player:getQuestStatus(CRYSTAL_WAR, DOWNWARD_HELIX) == QUEST_ACCEPTED and player:getVar("DownwardHelix") == 2) then
        cs = 0x0003;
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
    if (csid == 0x0003) then
        player:setVar("DownwardHelix",3);
    end
end;