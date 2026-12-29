---------------------------------------------------
-- Substitute
-- Escapes the active target from the zone (Escape effect).
-- Ported from LSB ee1f794 actions/mobskills/substitute.lua.
-- Solo players are unaffected; pets/non-PCs are skipped.
---------------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/teleports");
require("scripts/globals/msg");
---------------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(msgBasic.NONE);

    if (not target:isPC()) then
        return 0;
    end

    -- Same-zone party size; Escape only when not solo
    if (target:getPartySize() <= 1) then
        return 0;
    end

    target:addStatusEffectEx(EFFECT_TELEPORT, 0, TELEPORT_ESCAPE, 0, 3);
    return 0;
end
