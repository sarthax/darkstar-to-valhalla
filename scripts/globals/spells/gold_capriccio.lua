-----------------------------------------
-- Spell: Gold Capriccio
-- Enhances resistance against petrification for party members within the area of effect.
-----------------------------------------
require("scripts/globals/status");
-----------------------------------------

function onMagicCastingCheck(caster, target, spell)
    return 0;
end;

function onSpellCast(caster, target, spell)
    local sLvl = caster:getSkillLevel(SKILL_SNG);
    local iLvl = caster:getWeaponSkillLevel(SLOT_RANGED);

    local power = 20;
    if (sLvl + iLvl > 200) then
        power = power + math.floor((sLvl + iLvl - 200) / 10);
    end
    if (power > 80) then
        power = 80;
    end
    local iBoost = caster:getMod(MOD_ALL_SONGS_EFFECT);
    power = math.floor(power + iBoost * 8);

    if (caster:hasStatusEffect(EFFECT_SOUL_VOICE)) then
        power = math.floor(power * 2);
    elseif (caster:hasStatusEffect(EFFECT_MARCATO)) then
        power = math.floor(power * 1.5);
    end
    caster:delStatusEffect(EFFECT_MARCATO);

    local duration = 120;
    duration = math.floor(duration * ((iBoost * 0.1) + (caster:getMod(MOD_SONG_DURATION_BONUS) / 100) + 1));

    if (caster:hasStatusEffect(EFFECT_TROUBADOUR)) then
        duration = math.floor(duration * 2);
    end

    if not (target:addBardSong(caster, EFFECT_CAPRICCIO, power, 0, duration, caster:getID(), 0, 1)) then
        spell:setMsg(75);
    end

    return EFFECT_CAPRICCIO;
end;
