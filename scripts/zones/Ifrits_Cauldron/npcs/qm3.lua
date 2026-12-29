-----------------------------------
-- Area: Ifrit's Cauldron
-- NPC:  ???
-- Involved in Quest: Weaponskill Trials (Annals of Truth)
-- !pos 118.794, 19.986, 143.763
-- Mob id 17617165 from sql/mob_spawn_points.sql; qm coords from sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Ifrits_Cauldron/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Ifrits_Cauldron/TextIDs");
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
    if (wsQuest.onAnnalsQm(player, 17617165, SENSE_OMINOUS_PRESENCE) == false) then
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
