-----------------------------------
--  Area: Windurst Woods
--   NPC: A.M.A.N. Validator
--  Type: Deeds of Heroism rewards
-----------------------------------
package.loaded["scripts/zones/Windurst_Woods/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Windurst_Woods/TextIDs");
require("scripts/globals/aman_validator");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    validatorOnTrigger(player, 976);
end;

function onEventUpdate(player,csid,option)
    if (csid == 976) then
        validatorOnEventUpdate(player, option, ITEM_CANNOT_BE_OBTAINED);
    end
end;

function onEventFinish(player,csid,option)
end;
