-----------------------------------
-- Area: La Vaule [S]
-- BCNM: Purple, The New Black (WotG07)
-- bcnmId: 2721 (LSB bcnm_records / battlefield_ids)
-- Mob: Galarhigg (17125681 / 17125682 / 17125683)
-----------------------------------
package.loaded["scripts/zones/La_Vaule_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/missions");
require("scripts/zones/La_Vaule_[S]/TextIDs");

-----------------------------------
-- onBcnmRegister
-----------------------------------

function onBcnmRegister(player,instance)
end;

-----------------------------------
-- onBcnmEnter
-----------------------------------

function onBcnmEnter(player,instance)
end;

-----------------------------------
-- onBcnmLeave
-----------------------------------

function onBcnmLeave(player,instance,leavecode)
    if (leavecode == 2) then -- win
        if (player:getCurrentMission(WOTG) == PURPLE_THE_NEW_BLACK and player:getVar("PurpleTheNewBlack") == 1) then
            player:setVar("PurpleTheNewBlack", 2);
            player:startEvent(0x7d01,1,1,1,instance:getTimeInside(),1,0,0);
        else
            player:startEvent(0x7d01,1,1,1,instance:getTimeInside(),1,0,1);
        end
    elseif (leavecode == 4) then
        player:startEvent(0x7d02);
    end
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
    if (csid == 0x7d01) then
        -- LSB 07_Purple_The_New_Black: reposition into La Vaule [S] for epilogue CS 6
        if (player:getCurrentMission(WOTG) == PURPLE_THE_NEW_BLACK and player:getVar("PurpleTheNewBlack") == 2) then
            player:setPos(-260.44, 0.134, -156.652, 192, 85);
        end
    end
end;
