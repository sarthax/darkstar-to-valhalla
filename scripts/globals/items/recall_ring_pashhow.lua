-----------------------------------------
-- ID: 15842
-- Item: Recall Ring: Pashhow
-- Enchantment: Recall
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/recall_ring_pashhow.lua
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
    if (target:hasKeyItem(PASHHOW_GATE_CRYSTAL) == false) then
        result = 445;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffectEx(EFFECT_TELEPORT,0,RECALL_PASHH,0,1);
end;
