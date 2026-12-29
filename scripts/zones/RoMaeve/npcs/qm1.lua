-----------------------------------
-- Area: RoMaeve
-- NPC:  ???
-- Involved in Quest: Weaponskill Trials (Annals of Truth)
-- !pos 197.329, -8.086, -27.451
-- Mob id 17277126 from sql/mob_spawn_points.sql; qm coords from sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/RoMaeve/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/RoMaeve/TextIDs");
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
    if (wsQuest.onAnnalsQm(player, 17277126, SENSE_OMINOUS_PRESENCE) == false) then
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
