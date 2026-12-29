-----------------------------------
-- Area: Chateau d'Oraguille
-- NPC:  Curilla
-- Starts and Finishes Quest: The General's Secret, Enveloped in Darkness, Peace for the Spirit,
-- Old Wounds, Lure of the Wildcat (San d'Oria)
-- !pos 27 0.1 0.1 233
-----------------------------------
package.loaded["scripts/zones/Chateau_dOraguille/TextIDs"] = nil;
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");
require("scripts/zones/Chateau_dOraguille/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    if (player:getQuestStatus(SANDORIA,OLD_WOUNDS) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        if (wsQuest.onTrialWeaponTrade(player, trade, wsQuest.ITEM_SAPARA_OF_TRIALS, 45, 44)) then
            return;
        end
    end

    if (player:getQuestStatus(SANDORIA,FLYERS_FOR_REGINE) == QUEST_ACCEPTED) then
        if (trade:hasItemQty(532,1) and trade:getItemCount() == 1) then -- Trade Magicmart_flyer
            player:messageSpecial(FLYER_REFUSED);
        end
    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local oldWounds = player:getQuestStatus(SANDORIA, OLD_WOUNDS);
    if (oldWounds == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(48);
        elseif (player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
            player:startEvent(47);
        else
            local hasItem = 0;
            if (player:hasItem(wsQuest.ITEM_SAPARA_OF_TRIALS)) then
                hasItem = 1;
            end
            player:startEvent(46, hasItem);
        end
        return;
    elseif (oldWounds == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_SWD, wsQuest.ITEM_SAPARA_OF_TRIALS)) then
        player:startEvent(43);
        return;
    end

    local mLvL = player:getMainLvl();
    local mJob = player:getMainJob();
    local theGeneralSecret = player:getQuestStatus(SANDORIA,THE_GENERAL_S_SECRET);
    local envelopedInDarkness = player:getQuestStatus(SANDORIA,ENVELOPED_IN_DARKNESS);
    local peaceForTheSpirit = player:getQuestStatus(SANDORIA,PEACE_FOR_THE_SPIRIT);
    local WildcatSandy = player:getVar("WildcatSandy");

    if (player:getQuestStatus(SANDORIA,LURE_OF_THE_WILDCAT_SAN_D_ORIA) == QUEST_ACCEPTED and player:getMaskBit(WildcatSandy,15) == false) then
        player:startEvent(0x0232);
    elseif (theGeneralSecret == QUEST_AVAILABLE and player:getFameLevel(SANDORIA) >= 2) then
        player:startEvent(0x0037); -- Start Quest "The General's Secret"
    elseif (mJob == 5 and mLvL >= AF2_QUEST_LEVEL and player:getQuestStatus(SANDORIA,THE_CRIMSON_TRIAL) == QUEST_COMPLETED and envelopedInDarkness == QUEST_AVAILABLE) then
        player:startEvent(0x005E); -- Start Quest "Enveloped in Darkness"
    elseif (player:hasKeyItem(OLD_POCKET_WATCH) and player:hasKeyItem(OLD_BOOTS) == false) then
        player:startEvent(0x005D);
    elseif (player:hasKeyItem(OLD_BOOTS) and player:getVar("needs_crawler_blood") == 0) then
        player:startEvent(0x0065);
    elseif (player:getVar("needs_crawler_blood") == 1) then
        player:startEvent(0x0075);
    elseif (mJob == 5 and mLvL >= AF2_QUEST_LEVEL and envelopedInDarkness == QUEST_COMPLETED and peaceForTheSpirit == QUEST_AVAILABLE) then
        player:startEvent(0x006D); -- Start Quest "Peace for the Spirit"
    elseif (peaceForTheSpirit == QUEST_ACCEPTED) then
        player:startEvent(0x006C); -- Standard dialog during Peace of the spirit
    elseif (peaceForTheSpirit == QUEST_ACCEPTED and (player:getVar("peaceForTheSpiritCS") >= 2 and player:getVar("peaceForTheSpiritCS") <= 4)) then
        player:startEvent(0x0071);
    elseif (peaceForTheSpirit == QUEST_ACCEPTED and player:getVar("peaceForTheSpiritCS") == 5) then
        player:startEvent(0x0033);
    elseif (theGeneralSecret == QUEST_ACCEPTED and player:hasKeyItem(CURILLAS_BOTTLE_EMPTY)) then
        player:startEvent(0x0035);
    elseif (theGeneralSecret == QUEST_ACCEPTED and player:hasKeyItem(CURILLAS_BOTTLE_FULL)) then
        player:startEvent(0x0036);
    elseif (envelopedInDarkness == QUEST_COMPLETED and peaceForTheSpirit == QUEST_AVAILABLE) then
        player:startEvent(0x0072); -- Standard dialog after Enveloped in darkness
    elseif (peaceForTheSpirit == QUEST_COMPLETED) then
        player:startEvent(0x0034); -- Standard dialog after Peace of the spirit
    else
        player:startEvent(0x0212); -- Standard dialog
    end

end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);

    if (csid == 43) then
        wsQuest.begin(player, SANDORIA, OLD_WOUNDS, wsQuest.ITEM_SAPARA_OF_TRIALS, option);
    elseif (csid == 46) then
        wsQuest.onContEvent(player, SANDORIA, OLD_WOUNDS, wsQuest.ITEM_SAPARA_OF_TRIALS, option);
    elseif (csid == 44) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 48) then
        -- TODO(ID needs Claude lookup): SAVAGE_BLADE_LEARNED TextID
        wsQuest.complete(player, SANDORIA, OLD_WOUNDS, wsQuest.UNLOCK_SAVAGE_BLADE, SANDORIA, 20, nil);
    elseif (csid == 0x0037 and option == 1) then
        player:addQuest(SANDORIA,THE_GENERAL_S_SECRET)
        player:addKeyItem(CURILLAS_BOTTLE_EMPTY);
        player:messageSpecial(KEYITEM_OBTAINED,CURILLAS_BOTTLE_EMPTY);
    elseif (csid == 0x0036) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,16409); -- Lynx Baghnakhs
        else
            player:delKeyItem(CURILLAS_BOTTLE_FULL);
            player:addItem(16409);
            player:messageSpecial(ITEM_OBTAINED,16409); -- Lynx Baghnakhs
            player:addFame(SANDORIA,30);
            player:completeQuest(SANDORIA,THE_GENERAL_S_SECRET);
        end
    elseif (csid == 0x005E and option == 1) then
        player:addQuest(SANDORIA,ENVELOPED_IN_DARKNESS);
        player:addKeyItem(OLD_POCKET_WATCH);
        player:messageSpecial(KEYITEM_OBTAINED,OLD_POCKET_WATCH);
    elseif (csid == 0x006D and option == 1) then
        player:addQuest(SANDORIA,PEACE_FOR_THE_SPIRIT);
        player:setVar("needs_crawler_blood",0);
    elseif (csid == 0x0065) then
        player:setVar("needs_crawler_blood",1);
    elseif (csid == 0x0232) then
        player:setMaskBit(player:getVar("WildcatSandy"),"WildcatSandy",15,true);
    end

end;
