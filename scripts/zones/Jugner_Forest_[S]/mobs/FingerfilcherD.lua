-----------------------------------
-- Area: Jugner Forest [S]
--  NM:  Fingerfilcher Dradzad (spawn name FingerfilcherD)
-- Quest: Claws of the Griffon + LSB IDLE_DESPAWN 300
-----------------------------------
require("scripts/globals/titles");
require("scripts/globals/status");
require("scripts/globals/quests");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
end;

-----------------------------------
-- onMobEngaged Action
-----------------------------------

function onMobEngaged(mob,target)
end;

-----------------------------------
-- onMobFight Action
-----------------------------------

function onMobFight(mob,target)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    if (player:getQuestStatus(CRYSTAL_WAR, CLAWS_OF_THE_GRIFFON) == QUEST_ACCEPTED) then
        player:needToZone(true);
        player:setVar("FingerfilcherKilled",1);
    end
end;
