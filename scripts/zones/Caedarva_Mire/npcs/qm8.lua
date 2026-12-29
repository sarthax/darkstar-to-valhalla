-----------------------------------
-- Area: Caedarva Mire
-- NPC:  qm8
-- Gives Lamian Fang Key (once per Vana'diel day)
-- Ported from LSB ee1f794
-----------------------------------
package.loaded["scripts/zones/Caedarva_Mire/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Caedarva_Mire/TextIDs");
require("scripts/globals/npc_util");

local LAMIAN_FANG_KEY = 2219; -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- LSB VanadielUniqueDay → DSP VanadielDayOfTheYear (same codebase day idiom)
    if (player:getVar("[TIMER]Lamian_Fang_Key") ~= VanadielDayOfTheYear()) then
        if (npcUtil.giveItem(player, LAMIAN_FANG_KEY)) then
            player:setVar("[TIMER]Lamian_Fang_Key", VanadielDayOfTheYear());
        end
    else
        player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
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
end;
