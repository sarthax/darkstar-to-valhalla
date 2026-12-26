-----------------------------------
--  Area: Bastok Markets
--   NPC: A.M.A.N. Validator
--  Type: Deeds of Heroism rewards
-----------------------------------
package.loaded["scripts/zones/Bastok_Markets/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Bastok_Markets/TextIDs");
require("scripts/globals/aman_validator");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    validatorOnTrigger(player, 669);
end;

function onEventUpdate(player,csid,option)
    if (csid == 669) then
        validatorOnEventUpdate(player, option, ITEM_CANNOT_BE_OBTAINED);
    end
end;

function onEventFinish(player,csid,option)
end;
