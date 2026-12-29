-----------------------------------------
-- ID: 15841
-- Item: Recall Ring: Jugner
-- Enchantment: Recall
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/recall_ring_jugner.lua
-- via DSP teleport_ring_*.lua pattern; KI from keyitems.lua.
-----------------------------------------

require("scripts/globals/status");
require("scripts/globals/keyitems");
require("scripts/globals/teleports");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:hasKeyItem(JUGNER_GATE_CRYSTAL) == false) then
        result = 445;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffectEx(EFFECT_TELEPORT,0,RECALL_JUGNER,0,1);
end;
