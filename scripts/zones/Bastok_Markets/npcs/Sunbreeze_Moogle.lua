-----------------------------------
-- Area: Bastok Markets
-- NPC:  Sunbreeze Moogle (event guide, add-on; event Moogle row renamed so it does not run the Mog House Moogle script)
-- Instruction lines: the Bastok Markets client ids of the Windurst text (matched by identical text; not one fixed shift).
-----------------------------------
require("scripts/globals/settings");

local INSTRUCTIONS = { 8698, 12439, 12425, 12426, 12440, 12441, 12423 };

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    if (isSunbreeze2021AddonEnabled == nil and not pcall(require, "scripts/globals/events/sunbreeze_2021_addon")) then return; end
    if (not isSunbreeze2021AddonEnabled()) then return; end
    for _, id in ipairs(INSTRUCTIONS) do
        player:showText(npc, id);
    end
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
