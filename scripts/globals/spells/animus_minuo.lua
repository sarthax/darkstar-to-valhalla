-----------------------------------------
-- Spell: Animus Minuo
-- Suppresses enmity gain for target party member.
-- SCH Lv.85 | Enhancing | Element: Light
-- Sources: BG-Wiki Animus_Minuo (enmity -10, 3 min);
--          LSB data/spells.yaml ee1f794 (skill/element/jobs)
-----------------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local power = 10;
    local duration = 180;

    if (caster:hasStatusEffect(EFFECT_COMPOSURE) == true and caster:getID() == target:getID()) then
        duration = duration * 3;
    end

    if (target:addStatusEffect(EFFECT_ENMITY_DOWN,power,0,duration)) then
        spell:setMsg(230);
    else
        spell:setMsg(75);
    end

    return EFFECT_ENMITY_DOWN;
end;
