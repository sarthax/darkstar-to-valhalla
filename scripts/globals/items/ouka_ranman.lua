-----------------------------------------
-- ID: 4256
-- Ouka Ranman
-- Surrounds the user (and space in front of them) with falling cherry blossoms
-----------------------------------------

require("scripts/globals/roe");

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
    -- Records of Eminence: Petals of Recollection
    roeOnRecordTrigger(target, 388);
end;