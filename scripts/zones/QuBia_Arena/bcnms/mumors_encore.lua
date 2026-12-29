-----------------------------------
-- Area: Qu'Bia Arena
-- BCNM: Mumor's Encore  (bcnmId 534 = PLACEHOLDER, see sql/slices/sunbreeze-mumors-encore)
-- Ullegore (Corse -> Elvaan form) with Mumor as a scripted ally. Win = kill the Elvaan form.
-- Capture 473: Corse killed -> Elvaan form (same hate), at ~66% HP Mumor's Eternal Vana Illusion fails,
-- Ullegore uses Eternal Vana Dullness, Mumor falls and casts Shining Epilogue.
-----------------------------------
package.loaded["scripts/zones/QuBia_Arena/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/status");
require("scripts/globals/keyitems");
require("scripts/zones/QuBia_Arena/TextIDs");

local MUMOR_ENCORE_GROUP = 18814
local MUMOR_SPAWN = {-400.0, -202.125, 415.5, 64} -- capture 473 entity 17621562; !checknav before trusting

function onBcnmRegister(player,instance)
end;

function onBcnmEnter(player,instance)
    player:delKeyItem(AFTER_PARTY_PASS) -- client: "Lost key item: After-party pass" on entry
    local bf = player:getBattlefield()
    -- called once per entrant: only the first one brings Mumor in
    if (#bf:getAllies() == 0) then
        local mumor = bf:insertAlly(MUMOR_ENCORE_GROUP)
        if (mumor ~= nil) then
            mumor:setSpawn(MUMOR_SPAWN[1], MUMOR_SPAWN[2], MUMOR_SPAWN[3], MUMOR_SPAWN[4])
            mumor:spawn()
        end
    end
end;

function onBcnmLeave(player,instance,leavecode)
    if (leavecode == 2) then
        -- csid args follow the other Qu'Bia bcnms; 20-slot index is unverified for 534
        player:startEvent(0x7d01,1,1,1,instance:getTimeInside(),1,22,0);
    elseif (leavecode == 4) then
        player:startEvent(0x7d02);
    end
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
