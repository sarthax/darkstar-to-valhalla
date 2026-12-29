-----------------------------------------
-- Spell: Cait Sith
-- Summons Cait Sith to fight by your side
-- Sources: DSP pet_list.sql PET_CAIT_SITH=20;
--          pattern from scripts/globals/spells/carbuncle.lua;
--          LSB scripts/actions/spells/summoning/cait_sith.lua ee1f794
-----------------------------------------
require("scripts/globals/summon");
require("scripts/globals/pets");
require("scripts/globals/msg");
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    if (not caster:canUsePet()) then
        return msgBasic.CANT_BE_USED_IN_AREA;
    elseif (caster:hasPet()) then
        return msgBasic.ALREADY_HAS_A_PET;
    else
        return 0;
    end
end;

function onSpellCast(caster,target,spell)
    caster:spawnPet(PET_CAIT_SITH);

    return 0;
end;
