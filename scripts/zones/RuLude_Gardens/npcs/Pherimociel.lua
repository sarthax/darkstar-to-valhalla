-----------------------------------
-- Area: Ru'Lude Gardens
-- NPC:  Pherimociel
-- Involved in mission: COP 1-2
-- !pos -31.627 1.002 67.956 243
-----------------------------------
package.loaded["scripts/zones/RuLude_Gardens/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/missions");
require("scripts/zones/RuLude_Gardens/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
      local Hrandom =math.random();

    if (player:getCurrentMission(COP) == BELOW_THE_ARKS and player:getVar("PromathiaStatus") == 0) then
        player:startEvent(0x0018);
    elseif (player:getCurrentMission(COP) == BELOW_THE_ARKS and player:getVar("PromathiaStatus") == 1) then
        player:startEvent(0x0019);
    elseif (player:getCurrentMission(COP) == THREE_PATHS  and  player:getVar("COP_Tenzen_s_Path") == 3) then
        player:startEvent(0x003A);
    elseif (player:getCurrentMission(COP) == FOR_WHOM_THE_VERSE_IS_SUNG  and  player:getVar("PromathiaStatus") == 0) then
        player:startEvent(0x273E);
    elseif (player:getCurrentMission(COP) == A_PLACE_TO_RETURN and player:getVar("PromathiaStatus") == 1) then
        if (Hrandom<0.2) then
          player:startEvent(0x001B);
        elseif (Hrandom<0.6) then
          player:startEvent(0x001C);
        else
          player:startEvent(0x001D);
        end
    elseif (player:getCurrentMission(COP) == MORE_QUESTIONS_THAN_ANSWERS  and  player:getVar("PromathiaStatus") == 0) then
        player:startEvent(0x2741);
    elseif (player:getCurrentMission(TOAU) == UNRAVELING_REASON and player:getVar("AhtUrganStatus") == 0) then
        -- LSB 40_Unraveling_Reason @ ee1f794: ship ready after timer + zone; else one-shot "not ready" CS
        if (player:getVar("TOAUM40_STARTDAY") ~= VanadielDayOfTheYear() and player:needToZone() == false) then
            player:startEvent(10098,0,0,0,0,0,0,0,0);
        else
            player:startEvent(10099);
        end
    else
        player:startEvent(0x009b);
    end

end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- printf("Update CSID: %u",csid);
    -- printf("Update RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("Finish CSID: %u",csid);
    -- printf("Finish RESULT: %u",option);

    if (csid == 10098 and option == 1) then
        -- Keep upstream #222 option==1 + AhtUrganStatus + 0x273E paren fix.
        -- Confirm only; decline leaves status 0 so CS can replay without zoning (LSB).
        -- Warp to (0,0,0) so Wajaom Zone.lua onZoneIn fires CS 11→21→22 (retail entry).
        player:setVar("AhtUrganStatus", 1);
        player:setPos(0,0,0,0,51);
    elseif (csid == 10099) then
        player:needToZone(true);
    elseif (csid == 0x0018) then
        player:setVar("PromathiaStatus",1); -- first cs mission 1.2 has been seen YOU CAN NOW ENTER TO PROMYVION
        player:setVar("FirstPromyvionHolla",1);
        player:setVar("FirstPromyvionMea",1);
        player:setVar("FirstPromyvionDem",1);
    elseif (csid == 0x003A) then
        player:setVar("COP_Tenzen_s_Path",4);
    elseif (csid == 0x273E or csid == 0x2741) then
        -- Was `csid == 0x273E or 0x2741` (always true in Lua) — upstream #222
        player:setVar("PromathiaStatus",1);
    end
end;
