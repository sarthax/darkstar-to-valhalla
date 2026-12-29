-----------------------------------
-- Shared helpers for weaponskill unlock (trial weapon) quests.
-- IDs sourced from sql/weapon_skills.sql unlock_id, sql/item_*.sql,
-- scripts/globals/keyitems.lua, and LSB ee1f794 quest scripts.
-----------------------------------
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/npc_util");

wsQuest = wsQuest or {};

-- unlock_id values from sql/weapon_skills.sql
wsQuest.UNLOCK_ASURAN_FISTS   = 1;
wsQuest.UNLOCK_EVISCERATION   = 2;
wsQuest.UNLOCK_SAVAGE_BLADE   = 3;
wsQuest.UNLOCK_GROUND_STRIKE  = 4;
wsQuest.UNLOCK_DECIMATION     = 5;
wsQuest.UNLOCK_STEEL_CYCLONE  = 6;
wsQuest.UNLOCK_SPIRAL_HELL    = 7;
wsQuest.UNLOCK_IMPULSE_DRIVE  = 8;
wsQuest.UNLOCK_BLADE_KU       = 9;
wsQuest.UNLOCK_TACHI_KASHA    = 10;
wsQuest.UNLOCK_BLACK_HALO     = 11;
wsQuest.UNLOCK_RETRIBUTION    = 12;
wsQuest.UNLOCK_EMPYREAL_ARROW = 13;
wsQuest.UNLOCK_DETONATOR      = 14;

-- Trial weapon item ids from sql/item_basic.sql / item_weapon.sql
wsQuest.ITEM_AXE_OF_TRIALS      = 16735;
wsQuest.ITEM_SCYTHE_OF_TRIALS   = 16793;
wsQuest.ITEM_SPEAR_OF_TRIALS    = 16892;
wsQuest.ITEM_SWORD_OF_TRIALS    = 16952;
wsQuest.ITEM_CLUB_OF_TRIALS     = 17456;
wsQuest.ITEM_KNUCKLES_OF_TRIALS = 17507;
wsQuest.ITEM_POLE_OF_TRIALS     = 17527;
wsQuest.ITEM_DAGGER_OF_TRIALS   = 17616;
wsQuest.ITEM_SAPARA_OF_TRIALS   = 17654;
wsQuest.ITEM_KODACHI_OF_TRIALS  = 17773;
wsQuest.ITEM_TACHI_OF_TRIALS    = 17815;
wsQuest.ITEM_PICK_OF_TRIALS     = 17933;
wsQuest.ITEM_BOW_OF_TRIALS      = 18144;
wsQuest.ITEM_GUN_OF_TRIALS      = 18146;

wsQuest.WS_POINTS_REQUIRED = 300;

-- True when player can start a trial-weapon WS quest for this skill/item.
-- minSkill defaults to 240 (most WS unlocks); Cloak and Dagger uses 230,
-- The Potential Within / Bugi Soden use 250 (LSB ee1f794).
function wsQuest.canStart(player, skillId, trialItemId, minSkill)
    if (minSkill == nil) then
        minSkill = 240;
    end
    return player:canEquipItem(trialItemId, true)
        and player:getSkillLevel(skillId) >= minSkill
        and player:hasKeyItem(WEAPON_TRAINING_GUIDE) == false;
end

-- Trade handler for a finished/unfinished trial weapon.
-- Returns true if the trade was handled (event started).
-- unfinishedEvent: shown when ws points < 300
-- finishedEvent: shown when ws points >= 300
function wsQuest.onTrialWeaponTrade(player, trade, trialItemId, unfinishedEvent, finishedEvent)
    if (trade:hasItemQty(trialItemId, 1) and trade:getItemCount() == 1) then
        local traded = trade:getItem();
        local wsPoints = 0;
        if (traded ~= nil and traded.getWeaponskillPoints ~= nil) then
            wsPoints = traded:getWeaponskillPoints();
        end
        if (wsPoints < wsQuest.WS_POINTS_REQUIRED) then
            player:startEvent(unfinishedEvent);
        else
            player:startEvent(finishedEvent);
        end
        return true;
    end
    return false;
end

-- Begin quest: give trial weapon (if needed) + Weapon Training Guide.
-- If requireOption is true (default), option must be 1 (LSB San d'Oria / Jeuno style).
-- Bastok WS quests begin without an option check (LSB Metalworks / Mines / Port Bastok).
-- Returns true if quest began.
function wsQuest.begin(player, logId, questId, trialItemId, option, requireOption)
    if (requireOption == nil) then
        requireOption = true;
    end
    if (requireOption and option ~= 1) then
        return false;
    end
    if (player:hasItem(trialItemId) == false) then
        if (npcUtil.giveItem(player, trialItemId) == false) then
            return false;
        end
    end
    npcUtil.giveKeyItem(player, WEAPON_TRAINING_GUIDE);
    player:addQuest(logId, questId);
    return true;
end

-- Reissue trial weapon or abandon quest from the "cont 1" event.
-- abandonOption defaults to 2 (San d'Oria / Bastok / Jeuno); Windurst uses 3.
-- If reissueUnlessAbandon is true (Norg Potential Within / Bugi Soden), reissue
-- whenever option ~= abandonOption and the player lacks the trial weapon.
function wsQuest.onContEvent(player, logId, questId, trialItemId, option, abandonOption, reissueUnlessAbandon)
    if (abandonOption == nil) then
        abandonOption = 2;
    end
    if (option == abandonOption) then
        player:delQuest(logId, questId);
        player:delKeyItem(WEAPON_TRAINING_GUIDE);
        player:delKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH);
    elseif (player:hasItem(trialItemId) == false) then
        if (reissueUnlessAbandon or option == 1) then
            npcUtil.giveItem(player, trialItemId);
        end
    end
end

-- After trading a finished trial weapon: take it and give the map KI.
function wsQuest.onFinishedWeapon(player)
    player:tradeComplete();
    npcUtil.giveKeyItem(player, MAP_TO_THE_ANNALS_OF_TRUTH);
end

-- Final turn-in: learn WS and clear KIs.
-- learnedTextId must be a sourced zone TextID (LSB IDs.lua adjusted to this tree).
function wsQuest.complete(player, logId, questId, unlockId, fameArea, fameAmount, learnedTextId)
    player:delKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH);
    player:delKeyItem(ANNALS_OF_TRUTH);
    player:delKeyItem(WEAPON_TRAINING_GUIDE);
    player:addLearnedWeaponskill(unlockId);
    player:messageSpecial(learnedTextId);
    if (fameArea ~= nil and fameAmount ~= nil) then
        player:addFame(fameArea, fameAmount);
    end
    player:completeQuest(logId, questId);
end

-- ??? pop / KI collection for the Annals NM.
-- Returns true if an action was taken.
function wsQuest.onAnnalsQm(player, mobId, senseTextId)
    if (player:getLocalVar("killed_wsnm") == 1) then
        player:setLocalVar("killed_wsnm", 0);
        npcUtil.giveKeyItem(player, ANNALS_OF_TRUTH);
        return true;
    elseif (player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)
        and player:hasKeyItem(ANNALS_OF_TRUTH) == false
        and GetMobAction(mobId) == 0) then
        player:messageSpecial(senseTextId);
        SpawnMob(mobId):updateClaim(player);
        return true;
    end
    return false;
end

function wsQuest.onAnnalsNmDeath(mob, player)
    if (player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
        player:setLocalVar("killed_wsnm", 1);
    end
end
