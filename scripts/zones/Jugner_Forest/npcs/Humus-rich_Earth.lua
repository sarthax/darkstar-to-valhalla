-----------------------------------
-- Area: Jugner Forest
-- NPC: Humus-rich Earth (17203889)
-- Ported from LandSandBoat ee1f794
-----------------------------------
package.loaded["scripts/zones/Jugner_Forest/TextIDs"] = nil;
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/zones/Jugner_Forest/TextIDs");

-- Text IDs from docs/voidwatch/research/zone_pulls/z104/JUGNER_FOREST/dialog.yml
local DRAWN_UNWANTED_ATTENTION = 11906;
local SENSE_UNUSUAL_PRESENCE = 11908;
local DELIVER_TO_AMAURA = 11910;
local CERNUNNOS = 17203677;

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 3) then
        player:startEvent(33, 104, 0, 0, 53);
        return;
    end
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 4) then
        if (player:getLocalVar("Wotg10Defeated") == 1) then
            player:startEvent(34, 104, 300, 200, 100, 0, 1648, 0, 0);
        else
            local mob = GetMobByID(CERNUNNOS);
            if (mob ~= nil and not mob:isSpawned()) then
                SpawnMob(CERNUNNOS):updateClaim(player);
                player:messageSpecial(DRAWN_UNWANTED_ATTENTION);
            else
                player:messageSpecial(SENSE_UNUSUAL_PRESENCE);
            end
        end
        return;
    end
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 5) then
        player:messageSpecial(DELIVER_TO_AMAURA, CERNUNNOS_RESIN);
        return;
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- WotG mission 10
    if (csid == 33 and player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT) then
        player:setVar("Wotg10Status", 4);
    end
    -- WotG mission 10
    if (csid == 34 and player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT) then
        player:addKeyItem(CERNUNNOS_RESIN);
        player:messageSpecial(KEYITEM_OBTAINED, CERNUNNOS_RESIN);
        player:setLocalVar("Wotg10Defeated", 0);
        player:setVar("Wotg10Status", 5);
    end
end;
