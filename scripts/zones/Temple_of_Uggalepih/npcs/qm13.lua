-----------------------------------
-- Area: Temple of Uggalepih
-- NPC:  ??? (San dOria Mission 8-2)
-- !pos -68 -17 -153
-----------------------------------
package.loaded["scripts/zones/Temple_of_Uggalepih/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Temple_of_Uggalepih/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/missions");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- Lightbringer: any-order key pieces once MissionStatus >= 2 (LSB 8_2_Lightbringer)
    if (player:getCurrentMission(SANDORIA) == LIGHTBRINGER
        and player:getVar("MissionStatus") >= 2
        and player:hasKeyItem(PIECE_OF_A_BROKEN_KEY3) == false) then
        player:setVar("MissionStatus", player:getVar("MissionStatus") + 1);
        player:addKeyItem(PIECE_OF_A_BROKEN_KEY3);
        player:messageSpecial(KEYITEM_OBTAINED,PIECE_OF_A_BROKEN_KEY3);
    else
        player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
    end
end;
