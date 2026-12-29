-----------------------------------
-- Area: Quicksand Caves
--  MOB: Centurio IV-VII
-- Pops in Bastok mission 8-1 "The Chains that Bind Us"
-----------------------------------
package.loaded["scripts/zones/Quicksand_Caves/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Quicksand_Caves/TextIDs");
require("scripts/globals/missions");

local NM_CENTURIO = 17629187;
local NM_TRIARIUS = 17629188;
local NM_PRINCEPS = 17629189;

local function allNMsDown(excludeId)
    local ids = {NM_CENTURIO, NM_TRIARIUS, NM_PRINCEPS};
    for _, id in ipairs(ids) do
        if (id ~= excludeId) then
            local action = GetMobAction(id);
            -- 0 = none / despawned; 21-23 = death animations
            if not (action == 0 or (action >= 21 and action <= 23)) then
                return false;
            end
        end
    end
    return true;
end

-----------------------------------
-- onMobSpawn Action
-----------------------------------
function onMobSpawn(mob)
end;

-----------------------------------
-- onMobDisengage Action
-----------------------------------
function onMobDisengage(mob)
    local self = mob:getID();
    DespawnMob(self, 120);
end;

-----------------------------------
-- onMobDeath Action
-----------------------------------
function onMobDeath(mob, player, isKiller)
    if (player:getCurrentMission(BASTOK) == THE_CHAINS_THAT_BIND_US and player:getVar("MissionStatus") == 1) then
        if (allNMsDown(mob:getID())) then
            -- Per-player progress when all three are down (LSB 8_1_The_Chains_That_Bind_Us)
            local players = player:getAlliance();
            for _, member in ipairs(players) do
                if (member ~= nil
                    and member:getCurrentMission(BASTOK) == THE_CHAINS_THAT_BIND_US
                    and member:getVar("MissionStatus") == 1) then
                    member:setVar("MissionStatus", 2);
                end
            end
            SetServerVariable("Bastok8-1LastClear", os.time());
        end
    end
end;

-----------------------------------
-- onMobDespawn Action
-----------------------------------
function onMobDespawn(mob)
    local mobsup = GetServerVariable("BastokFight8_1");
    SetServerVariable("BastokFight8_1",mobsup - 1);

    if (GetServerVariable("BastokFight8_1") == 0) then
        local npc = GetNPCByID(17629738); -- qm6
        if (npc ~= nil) then
            npc:setStatus(0); -- Reappear
        end
    end
end;
