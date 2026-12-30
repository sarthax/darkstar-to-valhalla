-----------------------------------
-- Area: Grauberg [S]
-- NPC: Veridical Conflux (17142630)
-- Keep #176 handlers (M43–48 / Time Slips Away punch-bug trade CS 35);
-- add M46 When Wills Collide punch-bug trade CS 42 alongside.
-----------------------------------
package.loaded["scripts/zones/Grauberg_[S]/TextIDs"] = nil;
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/zones/Grauberg_[S]/TextIDs");

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
    -- WotG mission 45 (#176) Time Slips Away
    if (player:getCurrentMission(WOTG) == TIME_SLIPS_AWAY and trade:hasItemQty(2977, 1) and trade:getItemCount() == 1) then
        player:startEvent(35, 64, 23, 1756, 0, 0, 0, 0, 0);
        return;
    end
    -- WotG46 When Wills Collide (#113) — trade Punch Bug → BOTTLED_PUNCH_BUG (LSB CS 42)
    if (player:getCurrentMission(WOTG) == WHEN_WILLS_COLLIDE
        and player:hasKeyItem(BOTTLED_PUNCH_BUG) == false
        and trade:hasItemQty(2977, 1) and trade:getItemCount() == 1) then
        player:startEvent(42, 76, 0, 1267351, 120, 0, 8323092, 0, 0);
        return;
    end
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 43 (#176)
    if (player:getCurrentMission(WOTG) == PILLAR_OF_HOPE) then
        local hasWeapons = (player:getEquipID(0) ~= 0 or player:getEquipID(1) ~= 0) and 1 or 0;
        player:startEvent(28, 89, 23, 1743, player:getVar("Wotg43Option"), 0, 0, 0, hasWeapons);
        return;
    end
    -- WotG mission 44 (#176)
    if (player:getCurrentMission(WOTG) == GLIMMER_OF_LIFE and player:getLocalVar("Wotg44MustZone") == 0 and player:getVar("Wotg44Timer") <= (VanadielYear() * 360 + VanadielDayOfTheYear())) then
        player:startEvent(34, 89, 23, 1756, 0, 0, 0, 0, 0);
        return;
    end
    -- WotG mission 45 (#176)
    if (player:getCurrentMission(WOTG) == TIME_SLIPS_AWAY) then
        player:startEvent(40, 89, 10, 1, 0, 0, 0, 0, 0);
        return;
    end
    -- WotG46 When Wills Collide — warp to Walk of Echoes (LSB CS 29)
    if (player:getCurrentMission(WOTG) == WHEN_WILLS_COLLIDE
        and player:hasKeyItem(BOTTLED_PUNCH_BUG)) then
        player:startEvent(29, 89, 6);
        return;
    end
    -- WotG51 Maiden of the Dusk — enter Walk of Echoes (LSB CS 38)
    if (player:getCurrentMission(WOTG) == MAIDEN_OF_THE_DUSK
        and player:getVar("MaidenOfDuskStatus") == 0) then
        local hasDeclined = player:getVar("MaidenOfDuskOption");
        player:startEvent(38, 89, 23, 1756, 0, 0, 0, hasDeclined, 0);
        return;
    end
    -- WotG mission 47 (#176)
    if (player:getCurrentMission(WOTG) == WHISPERS_OF_DAWN) then
        local hasWeapons = (player:getEquipID(0) ~= 0 or player:getEquipID(1) ~= 0) and 1 or 0;
        player:startEvent(26, 89, 23, 1756, 0, 0, 8323073, 0, hasWeapons);
        return;
    end
    -- WotG mission 48 (#176)
    if (player:getCurrentMission(WOTG) == A_DREAMY_INTERLUDE and player:getLocalVar("Wotg48MustZone") == 0 and player:getVar("Wotg48Timer") <= (VanadielYear() * 360 + VanadielDayOfTheYear())) then
        player:startEvent(36, 89, 1, 596904, 1000, 0, 8323089, 0, 0);
        return;
    end
    if (player:getCurrentMission(WOTG) == A_DREAMY_INTERLUDE and player:getLocalVar("Wotg48Seen") == 0) then
        player:setLocalVar("Wotg48Seen", 1);
        player:startEvent(27, 89, 12354, 59449, 120, 0, 8323089, 0, 0);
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
    if (csid == 28 and player:getCurrentMission(WOTG) == PILLAR_OF_HOPE) then
        if (option == 1) then
            player:completeMission(WOTG, PILLAR_OF_HOPE);
            player:addMission(WOTG, GLIMMER_OF_LIFE);
            player:setVar("Wotg43Option", 0);
            player:setVar("Wotg44Timer", (VanadielYear() * 360 + VanadielDayOfTheYear()) + 1);
            player:setLocalVar("Wotg44MustZone", 1);
        else
            player:setVar("Wotg43Option", 1);
        end
    elseif (csid == 34 and player:getCurrentMission(WOTG) == GLIMMER_OF_LIFE) then
        player:completeMission(WOTG, GLIMMER_OF_LIFE);
        player:addMission(WOTG, TIME_SLIPS_AWAY);
        player:setVar("Wotg44Timer", 0);
    elseif (csid == 35 and player:getCurrentMission(WOTG) == TIME_SLIPS_AWAY) then
        player:addKeyItem(BOTTLED_PUNCH_BUG);
        player:messageSpecial(KEYITEM_OBTAINED, BOTTLED_PUNCH_BUG);
        player:completeMission(WOTG, TIME_SLIPS_AWAY);
        player:addMission(WOTG, WHEN_WILLS_COLLIDE);
        player:tradeComplete();
    elseif (csid == 42) then
        player:tradeComplete();
        player:addKeyItem(BOTTLED_PUNCH_BUG);
        player:messageSpecial(KEYITEM_OBTAINED, BOTTLED_PUNCH_BUG);
    elseif (csid == 29 and option == 99
        and player:getCurrentMission(WOTG) == WHEN_WILLS_COLLIDE) then
        player:setPos(-700.042, 0.4, -441.301, 192, 182);
    elseif (csid == 38 and player:getCurrentMission(WOTG) == MAIDEN_OF_THE_DUSK) then
        if (option == 1) then
            player:setVar("MaidenOfDuskStatus", 1);
            player:setPos(-700.042, 0.399, -441.301, 192, 182);
        else
            player:setVar("MaidenOfDuskOption", 1);
        end
    elseif (csid == 26 and player:getCurrentMission(WOTG) == WHISPERS_OF_DAWN) then
        if (option == 1) then
            player:setVar("Wotg48Timer", (VanadielYear() * 360 + VanadielDayOfTheYear()) + 1);
            player:setLocalVar("Wotg48MustZone", 1);
            player:completeMission(WOTG, WHISPERS_OF_DAWN);
            player:addMission(WOTG, A_DREAMY_INTERLUDE);
        end
    elseif (csid == 36 and player:getCurrentMission(WOTG) == A_DREAMY_INTERLUDE) then
        player:completeMission(WOTG, A_DREAMY_INTERLUDE);
        player:addMission(WOTG, CAIT_IN_THE_WOODS);
        player:setVar("Wotg48Timer", 0);
    end
end;
