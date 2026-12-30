-----------------------------------
-- Area: Navukgo Execution Chamber
-- BCNM: Omens (BLU AF2) — LSB ee1f794 battlefield id 1122
-- Party-scale Immortal Flan: 1 primary + floor((n-1)/3) extras (max 5), matching
-- LSB scripts/battlefields/Navukgo_Execution_Chamber/omens.lua
-----------------------------------
package.loaded["scripts/zones/Navukgo_Execution_Chamber/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Navukgo_Execution_Chamber/TextIDs");

-- Primary Immortal Flan per battlefield area (LSB IMMORTAL_FLAN + (area-1)*7)
local FLAN_BASE = {
    [1] = 17039374,
    [2] = 17039381,
    [3] = 17039388,
};

local function countPlayers(instance)
    local players = instance:getPlayers();
    local n = 0;
    if (type(players) == "table") then
        for _ in pairs(players) do
            n = n + 1;
        end
    end
    return n;
end;

local function spawnPartyScaleFlans(instance)
    local area = instance:getBattlefieldNumber();
    local base = FLAN_BASE[area];
    if (base == nil) then
        return;
    end

    local n = countPlayers(instance);
    -- LSB: first flan at start; for every 3 members after the first, one extra
    local maxExtra = math.floor((n - 1) / 3);
    if (maxExtra > 5) then
        maxExtra = 5;
    end

    for offset = 1, maxExtra do
        local mobId = base + offset;
        local mob = GetMobByID(mobId);
        if (mob ~= nil and not mob:isSpawned()) then
            SpawnMob(mobId);
        end
    end
end;

-----------------------------------
-- After registering the BCNM via bcnmRegister(bcnmid)
-----------------------------------
function onBcnmRegister(player,instance)
end;

-----------------------------------
-- Physically entering the BCNM via bcnmEnter(bcnmid)
-----------------------------------
function onBcnmEnter(player,instance)
    spawnPartyScaleFlans(instance);
end;

-----------------------------------
-- Leaving the BCNM (LeaveCode 2 = win)
-----------------------------------
function onBcnmLeave(player,instance,leavecode)
    if (leavecode == 2) then
        player:startEvent(0x7d01,1,1,1,instance:getTimeInside(),1,2,0);
    elseif (leavecode == 4) then
        player:startEvent(0x7d02);
    end
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
    -- 32001 = 0x7d01 win exit
    if (csid == 32001) then
        if (player:getQuestStatus(AHT_URHGAN,OMENS) == QUEST_ACCEPTED and player:getVar("Omens_Prog") == 0) then
            player:setVar("Omens_Prog",1);
        end
    end
end;
