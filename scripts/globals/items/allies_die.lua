-----------------------------------------
-- ID: 5502
-- Allies' Die
-- Teaches the job ability Allies' Roll
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/allies_die.lua
-- Ability id from scripts/globals/ability.lua ABILITY_ALLIES_ROLL = 286.
-----------------------------------------

require("scripts/globals/ability");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    return target:canLearnAbility(ABILITY_ALLIES_ROLL);
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addLearnedAbility(ABILITY_ALLIES_ROLL);
end;
