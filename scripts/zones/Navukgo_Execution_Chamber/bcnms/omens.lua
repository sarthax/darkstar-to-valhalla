-----------------------------------
-- Area: Navukgo Execution Chamber
-- BCNM: Omens (BLU AF2) — LSB ee1f794 battlefield id 1122
-----------------------------------
package.loaded["scripts/zones/Navukgo_Execution_Chamber/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Navukgo_Execution_Chamber/TextIDs");

-----------------------------------
-- After registering the BCNM via bcnmRegister(bcnmid)
-----------------------------------
function onBcnmRegister(player,instance)
end;

-----------------------------------
-- Physically entering the BCNM via bcnmEnter(bcnmid)
-----------------------------------
function onBcnmEnter(player,instance)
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
