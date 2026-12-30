-----------------------------------
-- Area: Alzadaal Undersea Ruins
-- NPC: blank_transformations
-- !pos -529.704 0 649.682 72
-- Involved: Transformations (BLU AF3) — LSB ee1f794
-- NPC id 17072271 → sql/npc_list.sql (name blank_transformations)
-- Mob 17072129 Nepionic_Soulflayer → sql/mob_spawn_points.sql (non-zero pos)
-----------------------------------
package.loaded["scripts/zones/Alzadaal_Undersea_Ruins/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Alzadaal_Undersea_Ruins/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/titles");

local NEPIONIC_SOULFLAYER = 17072129; -- sql/mob_spawn_points.sql
local MAGUS_KEFFIYEH = 15265;         -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(AHT_URHGAN,TRANSFORMATIONS);
    local prog = player:getVar("Transformations_Prog");

    if (status == QUEST_ACCEPTED and prog == 3) then
        local existing = GetMobByID(NEPIONIC_SOULFLAYER);
        if (existing ~= nil and existing:isSpawned()) then
            return;
        end
        player:startEvent(4);
    elseif (status == QUEST_ACCEPTED and prog == 4) then
        player:startEvent(5);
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
    if (csid == 4) then
        -- Avoid editing Nepionic_Soulflayer.lua (open NM PR #249). DEATH listener instead.
        local existing = GetMobByID(NEPIONIC_SOULFLAYER);
        if (existing ~= nil and existing:isSpawned()) then
            return;
        end
        local mob = SpawnMob(NEPIONIC_SOULFLAYER);
        if (mob ~= nil) then
            mob:updateClaim(player);
            mob:setMobMod(MOBMOD_IDLE_DESPAWN,180);
            mob:addListener("DEATH","TRANSFORMATIONS_SOULFLAYER",function(mobArg,killer)
                if (killer ~= nil and killer:isPC()) then
                    if (killer:getQuestStatus(AHT_URHGAN,TRANSFORMATIONS) == QUEST_ACCEPTED
                            and killer:getVar("Transformations_Prog") == 3) then
                        killer:setVar("Transformations_Prog",4);
                    end
                end
            end);
        end
    elseif (csid == 5) then
        if (player:getFreeSlotsCount() > 0) then
            player:addItem(MAGUS_KEFFIYEH,1);
            player:messageSpecial(ITEM_OBTAINED,MAGUS_KEFFIYEH);
            player:addTitle(PARAGON_OF_BLUE_MAGE_EXCELLENCE);
            player:completeQuest(AHT_URHGAN,TRANSFORMATIONS);
            player:setVar("Transformations_Prog",0);
            -- LSB: The Beast Within opens after 60s. Charvar until that quest is ported.
            player:setVar("BeastWithin_Timer",os.time() + 60);
        else
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,MAGUS_KEFFIYEH);
        end
    end
end;
