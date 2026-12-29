-----------------------------------------
-- Spell: Adloquium
-- Gradually increases target's TP.
-- SCH Lv.88 | Enhancing | Element: Light
-- Sources: BG-Wiki Adloquium (10 TP/tick regain, 3 min);
--          LSB data/spells.yaml ee1f794 (skill/element/jobs)
-- Note: DSP regain effect applies MOD_REGAIN as power*10,
--       so power=1 yields the retail 10 TP/tick.
-----------------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local power = 1;
    local duration = 180;

    if (caster:hasStatusEffect(EFFECT_COMPOSURE) == true and caster:getID() == target:getID()) then
        duration = duration * 3;
    end

    if (target:addStatusEffect(EFFECT_REGAIN,power,3,duration)) then
        spell:setMsg(230);
    else
        spell:setMsg(75);
    end

    return EFFECT_REGAIN;
end;
