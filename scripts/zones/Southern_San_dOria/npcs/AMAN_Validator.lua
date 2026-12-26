-----------------------------------
--  Area: Southern San dOria
--   NPC: A.M.A.N. Validator
--  Type: Deeds of Heroism rewards
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Southern_San_dOria/TextIDs");
require("scripts/globals/aman_validator");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    validatorOnTrigger(player, 3610);
end;

function onEventUpdate(player,csid,option)
    if (csid == 3610) then
        validatorOnEventUpdate(player, option, ITEM_CANNOT_BE_OBTAINED);
    end
end;

function onEventFinish(player,csid,option)
end;
