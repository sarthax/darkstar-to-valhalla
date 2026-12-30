-----------------------------------
-- Area: Cape Teriggan
-- NPC:  ???
-- Involved in Quest: Weaponskill Trials (Annals of Truth)
-- !pos -156.929, -7.999, 198.128
-- Mob id 17240424 from sql/mob_spawn_points.sql; qm coords from sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Cape_Teriggan/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Cape_Teriggan/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/ws_quest");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (wsQuest.onAnnalsQm(player, 17240424, SENSE_OMINOUS_PRESENCE) == false) then
        player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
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
end;
