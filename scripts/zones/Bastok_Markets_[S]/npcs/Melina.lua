-----------------------------------
-- Area: Bastok_Markets_[S]
--  NPC: Melina
-- Type: Chocobo Renter
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/chocobo");
require("scripts/globals/status");
require("scripts/globals/missions");

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    local level = player:getMainLvl();

    if (player:hasKeyItem(CHOCOBO_LICENSE) and level >= 15 and player:hasCompletedMission(WOTG, BACK_TO_THE_BEGINNING)) then
        local price = getChocoboPrice(player);
        player:setLocalVar("chocoboPriceOffer", price);
        player:startEvent(6, price, player:getCurrency("allied_notes"), 0);
    else
        player:startEvent(7);
    end
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 6 and option == 0) then
        local price = player:getLocalVar("chocoboPriceOffer");
        if (price == 0 or player:getCurrency("allied_notes") < price) then
            return;
        end

        player:delCurrency("allied_notes", price);
        updateChocoboPrice(player, price);

        local duration = 900;
        if (player:getMainLvl() >= 20) then
            duration = 1800 + (player:getMod(MOD_CHOCOBO_RIDING_TIME) * 60);
        end
        player:addStatusEffectEx(EFFECT_MOUNTED, EFFECT_MOUNTED, 0, 0, duration, true);
        player:setPos(380, 0, 147, 192, 88);
    end
end;
