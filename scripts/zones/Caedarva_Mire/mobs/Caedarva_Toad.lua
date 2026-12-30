-----------------------------------
-- Area: Caedarva Mire
--  Mob: Caedarva Toad
-- Quest: The Wayward Automaton
-- Ported from LSB ee1f794
-- Mob id 17101145 from scripts/zones/Caedarva_Mire/IDs.lua / sql/mob_spawn_points.sql
-- Skipped: RES_RANK, BASE_DAMAGE_MULTIPLIER, weapon-skill cmb timer (no DSP binding)
-- Quest onMobDeath CharVar wired by quests-wayward-teatime (restack on nm-scripts-17)
-----------------------------------
require("scripts/globals/quests");
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_REGAIN, 100);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    local theWaywardAutomaton = player:getQuestStatus(AHT_URHGAN, THE_WAYWARD_AUTOMATION);
    local theWaywardAutomatonProgress = player:getVar("TheWaywardAutomatonProgress");

    if (theWaywardAutomaton == QUEST_ACCEPTED
        and theWaywardAutomatonProgress == 2
        and player:getVar("TheWaywardAutomatonNM") == 0) then
        player:setVar("TheWaywardAutomatonNM", 1);
    end
end;
