-----------------------------------------
-- Spell: Adventurer's Dirge
-- Reduces target party member's enmity.
-- Merit unlock (BRD group 2). Power = getMerit(MERIT_ADVENTURERS_DIRGE)
-- (era/packet −3 Enmity per upgrade; see merits.sql).
-- Sources: LSB ee1f794 adventurers_dirge.lua + dirge effect;
--          DSP mages_ballad.lua song pattern
-----------------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    return 0;
end;

function onSpellCast(caster,target,spell)
    local power = caster:getMerit(MERIT_ADVENTURERS_DIRGE);
    if (power < 1) then
        power = 3;
    end

    local iBoost = caster:getMod(MOD_ALL_SONGS_EFFECT);
    if (caster:hasStatusEffect(EFFECT_SOUL_VOICE)) then
        power = power * 2;
    elseif (caster:hasStatusEffect(EFFECT_MARCATO)) then
        power = power * 1.5;
    end
    caster:delStatusEffect(EFFECT_MARCATO);

    local duration = 120;
    duration = duration * ((iBoost * 0.1) + (caster:getMod(MOD_SONG_DURATION_BONUS) / 100) + 1);
    if (caster:hasStatusEffect(EFFECT_TROUBADOUR)) then
        duration = duration * 2;
    end

    if not (target:addBardSong(caster, EFFECT_DIRGE, power, 0, duration, caster:getID(), 0, 1)) then
        spell:setMsg(75);
    end

    return EFFECT_DIRGE;
end;
