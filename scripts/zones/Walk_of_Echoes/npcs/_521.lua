-----------------------------------
-- Area: Walk of Echoes
-- NPC:  Ornate Door (_521)
-- npc id 17523213 (sql/npc_list.sql)
-- WotG46 When Wills Collide / WotG51 Maiden of the Dusk
-- LSB: scripts/missions/wotg/46_When_Wills_Collide.lua
--      scripts/missions/wotg/51_Maiden_of_the_Dusk.lua
-----------------------------------
package.loaded["scripts/zones/Walk_of_Echoes/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Walk_of_Echoes/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == WHEN_WILLS_COLLIDE
        and player:getVar("WhenWillsStatus") == 0) then
        player:startEvent(1);
        return;
    end

    if (player:getCurrentMission(WOTG) == MAIDEN_OF_THE_DUSK
        and player:getVar("MaidenOfDuskStatus") == 2) then
        player:startEvent(5);
        return;
    end

    -- No BCNM: once Maiden status==3, advance straight to post-BCNM outro chain.
    if (player:getCurrentMission(WOTG) == MAIDEN_OF_THE_DUSK
        and player:getVar("MaidenOfDuskStatus") == 3) then
        player:setVar("MaidenOfDuskStatus", 4);
        player:setPos(-700.063, -17.6, -331.903, 64, 182);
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
    if (csid == 1 and player:getCurrentMission(WOTG) == WHEN_WILLS_COLLIDE) then
        -- LSB: Status=1 then BCNM win → Status=2. No BCNM yet: skip to outro.
        player:setVar("WhenWillsStatus", 2);
        player:setPos(-700.063, -17.6, -331.903, 64, 182);
    elseif (csid == 5 and player:getCurrentMission(WOTG) == MAIDEN_OF_THE_DUSK) then
        player:setVar("MaidenOfDuskStatus", 3);
    end
end;
