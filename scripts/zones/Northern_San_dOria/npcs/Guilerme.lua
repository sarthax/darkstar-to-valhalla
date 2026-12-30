-----------------------------------
--  Area: Northern San d'Oria
--  NPC:  Guillerme
--  Involved in Quest: Rosel the Armorer
--  Involved in Mission: ToAU Confessions of Royalty
--  @zone 231
-- !pos -4.500 0.000 99.000
-----------------------------------
package.loaded["scripts/zones/Northern_San_dOria/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Northern_San_dOria/TextIDs");
require("scripts/globals/settings");
require("scripts/globals/titles");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/missions");

-----------------------------------
-- Match LSB 05_Confessions_of_Royalty canEnterChateau
-----------------------------------
local function canEnterChateau(player)
    local pNation = player:getNation();
    local pRank = player:getRank();

    if (pRank >= 3) then
        return true;
    end

    if (pNation == NATION_SANDORIA and pRank >= 2) then
        return true;
    end

    -- Other nations: Emissary / Three Kingdoms (mission id >= 5)
    if (pNation ~= NATION_SANDORIA and player:getCurrentMission(pNation) >= 5) then
        return true;
    end

    return false;
end

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    -- "Flyers for Regine" conditional script
    local FlyerForRegine = player:getQuestStatus(SANDORIA,FLYERS_FOR_REGINE);

    if (FlyerForRegine == 1) then
        local count = trade:getItemCount();
        local MagicFlyer = trade:hasItemQty(532,1);
        if (MagicFlyer == true and count == 1) then
            player:messageSpecial(FLYER_REFUSED);
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    -- "Rosel the Armorer" quest status var
    local RoselTheArmorer = player:getQuestStatus(SANDORIA,ROSEL_THE_ARMORER);

    -- ToAU 5: players without Chateau access (LSB CS 810)
    if (player:getCurrentMission(TOAU) == CONFESSIONS_OF_ROYALTY
        and player:hasKeyItem(RAILLEFALS_LETTER)
        and canEnterChateau(player) == false) then
        player:startEvent(810);
    -- "Rosel the Armorer" - turn in receipt to prince
    elseif (RoselTheArmorer == QUEST_ACCEPTED and player:hasKeyItem(RECEIPT_FOR_THE_PRINCE)) then
        player:startEvent(0x01fb);
    else
        player:showText(npc,GUILERME_DIALOG);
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

    -- "Rosel the Armorer", give receipt to NPC:Guilerme
    if (csid == 0x01fb) then
        player:delKeyItem(RECEIPT_FOR_THE_PRINCE);
    elseif (csid == 810 and option == 1) then
        -- Force zone into Chateau for Confessions CS 563
        player:setVar("ToauConfessionsForceIn", 1);
        player:setPos(0, 0, -13, 192, 233);
    end

end;
