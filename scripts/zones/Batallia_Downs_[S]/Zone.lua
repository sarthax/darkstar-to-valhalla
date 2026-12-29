-----------------------------------
--
-- Zone: Batallia_Downs_[S] (84)
--
-----------------------------------
package.loaded["scripts/zones/Batallia_Downs_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/zones/Batallia_Downs_[S]/TextIDs");
require("scripts/globals/voidwalker");
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/globals/titles");

-----------------------------------
-- onInitialize
-----------------------------------

function onInitialize(zone)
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

    -- WotG mission 42 (#176) — completes on zone-in (no CS)
    if (player:getCurrentMission(WOTG) == FORGET_ME_NOT and player:getVar("Wotg42Status") == 2) then
        player:completeMission(WOTG, FORGET_ME_NOT);
        player:addMission(WOTG, PILLAR_OF_HOPE);
        player:setVar("Wotg42Status", 0);
        player:setVar("Wotg42Maw", 0);
        player:delKeyItem(LARGE_MEMORY_FRAGMENT1);
        player:delKeyItem(LARGE_MEMORY_FRAGMENT2);
        player:delKeyItem(LARGE_MEMORY_FRAGMENT3);
        player:delKeyItem(LARGE_MEMORY_FRAGMENT4);
    end

    -- WotG14 post-Everbloom CS chain (LSB 14_A_Nation_on_the_Brink)
    if (cs == -1 and player:getCurrentMission(WOTG) == A_NATION_ON_THE_BRINK) then
        local status = player:getVar("NationOnTheBrink");
        if (status == 2) then
            cs = 4;
        elseif (status == 3) then
            cs = 20;
        elseif (status == 4) then
            cs = 21;
        elseif (status == 5) then
            cs = 22;
        end
    end

    return cs;
end;

-----------------------------------
-- onRegionEnter
-----------------------------------

function onRegionEnter(player,region)
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    if (csid == 4 and option == 1) then
        player:updateEvent(player:getCampaignAllegiance(), 0, 1756, 0, 0, 0, 0, 0);
    end
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    if (csid == 4) then
        player:setVar("NationOnTheBrink", 3);
        player:setPos(399.999, 8.3, -269.999, 159, 84);
    elseif (csid == 20) then
        player:setVar("NationOnTheBrink", 4);
        player:setPos(399.999, 8.3, -269.999, 159, 84);
    elseif (csid == 21) then
        player:setVar("NationOnTheBrink", 5);
        player:setPos(399.999, 8.3, -269.999, 159, 84);
    elseif (csid == 22) then
        player:completeMission(WOTG, A_NATION_ON_THE_BRINK);
        player:addMission(WOTG, CROSSROADS_OF_TIME);
        player:addTitle(BATTLE_OF_JEUNO_VETERAN);
        player:setVar("NationOnTheBrink", 0);
        if (player:getFreeSlotsCount() > 0) then
            player:addItem(184); -- jeunoan_flag
            player:messageSpecial(ITEM_OBTAINED, 184);
        else
            player:setVar("NationFlagUnclaimed", 1);
        end
    end
end;
