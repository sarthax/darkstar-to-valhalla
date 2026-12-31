-----------------------------------
-- Area: Bastok_Markets_[S]
--  NPC: Kevan
-- Type: Letterbox turn-in
-----------------------------------
package.loaded["scripts/zones/Bastok_Markets_[S]/TextIDs"] = nil;
require("scripts/zones/Bastok_Markets_[S]/TextIDs");
require("scripts/globals/keyitems");

function onTrade(player, npc, trade)
    local boxes =
    {
        [2686] = THE_WORDS_OF_DONHU_I,    [2687] = THE_WORDS_OF_DONHU_II,
        [2688] = THE_WORDS_OF_DONHU_III,  [2689] = THE_WORDS_OF_DONHU_IV,
        [2690] = THE_WORDS_OF_DONHU_V,    [2691] = THE_WORDS_OF_DONHU_VI,
        [2692] = THE_WORDS_OF_DONHU_VII,  [2693] = THE_WORDS_OF_DONHU_VIII,
    };

    if (trade:getItemCount() ~= 1) then
        return;
    end

    for item, ki in pairs(boxes) do
        -- keep the box if its key item is already held
        if (trade:hasItemQty(item, 1) and not player:hasKeyItem(ki)) then
            player:tradeComplete();
            player:showText(npc, KEVAN_TURN_IN);
            player:addKeyItem(ki);
            player:messageSpecial(KEYITEM_OBTAINED, ki);
            return;
        end
    end
end;

function onTrigger(player, npc)
    player:startEvent(334);
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
end;
