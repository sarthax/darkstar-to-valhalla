---------------------------------------------
-- Noctoshield
-- Family: Avatar (Diabolos) — Phalanx.
-- Source: LSB ee1f794 + DSP pets/noctoshield.lua (power 13)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    skill:setMsg(MobBuffMove(mob, EFFECT_PHALANX, 13, 0, 120));
    return EFFECT_PHALANX;
end;
