-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Raustigne
-- @zone 80
-- !pos 4 -2 44
-- npc id 17105390 (sql/npc_list.sql)
-- Keep #113/#176 handlers (M09/11/20/25); add M21 Proof of Valor CS 148.
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/settings");
require("scripts/globals/missions");
require("scripts/globals/wotg_proof_of_valor");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- WotG09 Dancers in Distress (LSB 09_Dancers_in_Distress CS 86)
    if (player:getCurrentMission(WOTG) == DANCERS_IN_DISTRESS and player:getVar("DancersInDistress") == 0) then
        player:startEvent(86, player:getCampaignAllegiance(), 10, 1, 1, 3, 4, 8, 3);
        return;
    end

    -- WotG M21 Proof of Valor turn-in (LSB CS 148 @ >=20 signatures)
    if (wotg_proof_of_valor.onRaustigneTrigger(player)) then
        return;
    end

    -- WotG mission 11 (#176)
    if (player:getCurrentMission(WOTG) == A_SPOONFUL_OF_SUGAR and (player:getQuestStatus(CRYSTAL_WAR, CLAWS_OF_THE_GRIFFON) ~= QUEST_COMPLETED or player:getVar("BoyAndTheBeast") ~= 0)) then
        player:startEvent(87, player:getCampaignAllegiance(), 7, 0, 0, 0, 0, 3, 4095);
        return;
    end

    -- WotG mission 20 (#176)
    if (player:getCurrentMission(WOTG) == ON_THIN_ICE and (player:getQuestStatus(CRYSTAL_WAR, CLAWS_OF_THE_GRIFFON) ~= QUEST_COMPLETED or player:getVar("BoyAndTheBeast") ~= 0)) then
        player:startEvent(147, player:getCampaignAllegiance(), 16, 1);
        return;
    end

    -- WotG mission 25 (#176)
    if (player:getCurrentMission(WOTG) == THE_WILL_OF_THE_WORLD and (player:getQuestStatus(CRYSTAL_WAR, CLAWS_OF_THE_GRIFFON) ~= QUEST_COMPLETED or player:getVar("BoyAndTheBeast") ~= 0)) then
        player:startEvent(149, player:getCampaignAllegiance(), 5, 2964, 0, 0, 0, 1, 4095);
        return;
    end

    if (player:getQuestStatus(CRYSTAL_WAR, CLAWS_OF_THE_GRIFFON) == QUEST_COMPLETED and player:getVar("BoyAndTheBeast") == 0) then
        if (player:getCurrentMission(WOTG) == CAIT_SITH or player:hasCompletedMission(WOTG, CAIT_SITH)) then
            player:startEvent(0x0037);
        end
    else
        player:startEvent(0x0025E);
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
    if (wotg_proof_of_valor.onRaustigneFinish(player, csid, option)) then
        return;
    end

    if (csid == 86) then
        player:setVar("DancersInDistress", 1);
    elseif (csid == 87 and player:getCurrentMission(WOTG) == A_SPOONFUL_OF_SUGAR) then
        player:completeMission(WOTG, A_SPOONFUL_OF_SUGAR);
        player:addMission(WOTG, AFFAIRS_OF_STATE);
    elseif (csid == 147 and player:getCurrentMission(WOTG) == ON_THIN_ICE) then
        player:completeMission(WOTG, ON_THIN_ICE);
        player:addMission(WOTG, PROOF_OF_VALOR);
    elseif (csid == 149 and player:getCurrentMission(WOTG) == THE_WILL_OF_THE_WORLD) then
        player:completeMission(WOTG, THE_WILL_OF_THE_WORLD);
        player:addMission(WOTG, FATE_IN_HAZE);
    elseif (csid == 0x0037) then
        player:setVar("BoyAndTheBeast",1);
    end
end;
