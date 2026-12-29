-----------------------------------
-- Area: Temple of Uggalepih
-- NPC:  ???
-- Notes: Involved in Missions: San dOria 8-2
-- !pos -13 -17 -151 159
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
    -- Lightbringer: any-order key pieces only while MissionStatus 2–4 (base DSP range;
    -- do not allow re-trigger after _4fv advances to 6)
    if (player:getCurrentMission(SANDORIA) == LIGHTBRINGER
        and player:getVar("MissionStatus") >= 2
        and player:getVar("MissionStatus") <= 4
        and player:hasKeyItem(PIECE_OF_A_BROKEN_KEY1) == false) then
        player:setVar("MissionStatus", player:getVar("MissionStatus") + 1);
        player:addKeyItem(PIECE_OF_A_BROKEN_KEY1);
        player:messageSpecial(KEYITEM_OBTAINED,PIECE_OF_A_BROKEN_KEY1);
    else
        player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
    end
end;
