-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Rubahah
-- Standard Merchant NPC
-- Involved: Led Astray (LSB ee1f794)
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/shop");
require("scripts/globals/quests");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- Led Astray bit 1 of Stage (LSB isVarBitsSet Stage, 1)
    if (player:getQuestStatus(AHT_URHGAN, LED_ASTRAY) == QUEST_ACCEPTED
        and player:getVar("LedAstray_Prog") == 2
        and bit.band(player:getVar("LedAstray_Stage"), bit.lshift(1, 0)) == 0) then
        player:startEvent(811);
        return;
    end

    local stock =
    {
        629,  48, -- Millioncorn
        2237, 60, -- Imperial Flour (available only if AC is in the Al Zahbi)
        2214, 68, -- Imperial Rice (available only if AC is in the Al Zahbi)
        2271, 316 -- Coffee Beans (available only if AC is in the Al Zahbi)
    }
    showShop(player, STATIC, stock);
    player:showText(npc,RUBAHAH_SHOP_DIALOG);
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
    if (csid == 811) then
        local stage = player:getVar("LedAstray_Stage");
        if (bit.band(stage, bit.lshift(1, 1)) ~= 0) then
            -- Cacaroon already done
            player:setVar("LedAstray_Prog", 3);
            player:setVar("LedAstray_Stage", 0);
        else
            player:setVar("LedAstray_Stage", bit.bor(stage, bit.lshift(1, 0)));
        end
    end
end;
