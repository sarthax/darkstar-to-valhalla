---------------------------------------------
-- Reaving Wind
-- Family: Amphiptere
-- Description: Resets TP of targets in range.
-- Source: LSB ee1f794 scripts/actions/mobskills/reaving_wind.lua (adapted to DSP API)
-- LSB aura/knockback follow-up state not ported (needs mob script / captures).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/msg");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local reset = 0;
    if (target:getTP() == 0) then
        skill:setMsg(msgBasic.NO_EFFECT);
    else
        target:setTP(reset);
        skill:setMsg(msgBasic.TP_REDUCED);
    end
    return reset;
end;
