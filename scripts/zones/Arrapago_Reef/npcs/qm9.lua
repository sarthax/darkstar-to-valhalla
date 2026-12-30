-----------------------------------
-- Area: Arrapago Reef
-- NPC: qm9
-- !pos 311.088 -3.882 170.124 54
-- Involved: The Die is Cast (LSB ee1f794)
-- NPC id 16999042 → sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Arrapago_Reef/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Arrapago_Reef/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");
require("scripts/globals/status");

local BUKKI = 16998834; -- sql/mob_spawn_points.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(AHT_URHGAN, THE_DIE_IS_CAST);
    local prog = player:getVar("DieIsCast_Prog");

    if (status == QUEST_ACCEPTED and prog == 2) then
        player:startEvent(212);
    elseif (status == QUEST_ACCEPTED and prog == 3) then
        local existing = GetMobByID(BUKKI);
        if (existing ~= nil and existing:isSpawned()) then
            return;
        end
        -- Pop at qm9 coords (npc_list/LSB shared !pos — not invented).
        -- DEATH listener avoids a Bukki.lua that would duplicate open NM PRs #126/#300.
        local mob = SpawnMob(BUKKI);
        mob:updateClaim(player);
        mob:setPos(npc:getXPos(), npc:getYPos(), npc:getZPos());
        mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
        mob:addListener("DEATH", "DIE_IS_CAST_BUKKI", function(mobArg, killer)
            if (killer ~= nil and killer:isPC()) then
                if (killer:getQuestStatus(AHT_URHGAN, THE_DIE_IS_CAST) == QUEST_ACCEPTED
                    and killer:getVar("DieIsCast_Prog") == 3) then
                    killer:setVar("DieIsCast_Prog", 4);
                end
            end
        end);
        player:messageSpecial(SPINE_CHILL);
    elseif (status == QUEST_ACCEPTED and prog == 4) then
        player:startEvent(213);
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
    if (csid == 212) then
        player:setVar("DieIsCast_Prog", 3);
    elseif (csid == 213) then
        player:setVar("DieIsCast_Prog", 5);
        player:addKeyItem(BAG_OF_GOLD_PIECES);
        player:messageSpecial(KEYITEM_OBTAINED, BAG_OF_GOLD_PIECES);
    end
end;
