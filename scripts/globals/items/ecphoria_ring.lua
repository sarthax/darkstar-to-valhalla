-----------------------------------------
-- ID: 15817
-- Item: Ecphoria Ring
-- Item Effect: This item remedies amnesia.
-----------------------------------------

require("scripts/globals/status");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    return 0;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)

    if (target:hasStatusEffect(EFFECT_AMNESIA) == true) then
        target:delStatusEffect(EFFECT_AMNESIA);
    end
end;
