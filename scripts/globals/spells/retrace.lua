-----------------------------------------
-- Spell: Retrace
-- Transports player to their Allied Nation. Can cast on allies.
-- Obtained: BLM Level 55 (WotG)
--
-- Behavior from LSB ee1f794 scripts/actions/spells/black/retrace.lua
-- + scripts/globals/spells/enhancing_teleport.lua (campaign gate, duration 3).
-- Destinations: LSB xi.teleport.toAlliedNation / destination table.
-----------------------------------------

require("scripts/globals/status");
require("scripts/globals/teleports");
require("scripts/globals/msg");

-----------------------------------------
-- OnMagicCastingCheck
-----------------------------------------

function onMagicCastingCheck(caster,target,spell)
    if (target:hasStatusEffect(EFFECT_MOUNTED)) then
        return 48; -- <spell> cannot be cast on <target>.
    end

    if (target:getCampaignAllegiance() == 0) then
        return 48;
    end

    return 0;
end;

-----------------------------------------
-- OnSpellCast
-----------------------------------------

function onSpellCast(caster,target,spell)
    -- Duration 3 from LSB enhancing_teleport RETRACE entry.
    target:addStatusEffectEx(EFFECT_TELEPORT,0,TELEPORT_RETRACE,0,3);
    spell:setMsg(93);
    return 0;
end;
