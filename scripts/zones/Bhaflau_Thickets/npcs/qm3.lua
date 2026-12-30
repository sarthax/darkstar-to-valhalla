-----------------------------------
-- Area: Bhaflau Thickets
-- NPC: qm3
-- !pos 30.711 -32.838 580.932 52
-- Involved: The Prankster (LSB ee1f794)
-- NPC id 16990600 → sql/npc_list.sql (Valhalla coords; LSB !pos differs)
-----------------------------------
package.loaded["scripts/zones/Bhaflau_Thickets/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Bhaflau_Thickets/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");
require("scripts/globals/status");

local PLAGUE_CHIGOE = 16990417; -- sql/mob_spawn_points.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(AHT_URHGAN, THE_PRANKSTER);
    local prog = player:getVar("Prankster_Prog");

    if (status == QUEST_ACCEPTED and prog == 2) then
        local existing = GetMobByID(PLAGUE_CHIGOE);
        if (existing ~= nil and existing:isSpawned()) then
            return;
        end
        player:startEvent(1);
    elseif (status == QUEST_ACCEPTED and prog == 3) then
        player:startEvent(2);
    else
        player:messageSpecial(NOTHING_HAPPENS);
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
    if (csid == 1) then
        -- Pop at qm3 coords (npc_list 16990600). Mob SQL row is 0,0,0 — do not invent spawn coords.
        -- DEATH listener avoids a Plague_Chigoe.lua that would conflict with open NM work.
        local existing = GetMobByID(PLAGUE_CHIGOE);
        if (existing ~= nil and existing:isSpawned()) then
            return;
        end
        local qm = GetNPCByID(16990600);
        local mob = SpawnMob(PLAGUE_CHIGOE);
        if (mob ~= nil) then
            mob:updateClaim(player);
            if (qm ~= nil) then
                mob:setPos(qm:getXPos(), qm:getYPos(), qm:getZPos());
            end
            mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
            mob:addListener("DEATH", "PRANKSTER_CHIGOE", function(mobArg, killer)
                if (killer ~= nil and killer:isPC()) then
                    if (killer:getQuestStatus(AHT_URHGAN, THE_PRANKSTER) == QUEST_ACCEPTED
                        and killer:getVar("Prankster_Prog") == 2) then
                        killer:setVar("Prankster_Prog", 3);
                    end
                end
            end);
        end
    elseif (csid == 2) then
        player:setVar("Prankster_Prog", 0);
        player:addKeyItem(MAP_OF_CAEDARVA_MIRE);
        player:messageSpecial(KEYITEM_OBTAINED, MAP_OF_CAEDARVA_MIRE);
        player:completeQuest(AHT_URHGAN, THE_PRANKSTER);
    end
end;
