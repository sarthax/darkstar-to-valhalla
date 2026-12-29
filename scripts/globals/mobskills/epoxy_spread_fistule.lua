---------------------------------------------------
-- Epoxy Spread (Fistule / skill 2552)
-- AOE Bind — LSB ee1f794 duration 90.
-- Separate from epoxy_spread.lua (live skill 1319, duration 30).
---------------------------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");

---------------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local typeEffect = EFFECT_BIND;

    skill:setMsg(MobStatusEffectMove(mob, target, typeEffect, 1, 0, 90));

    return typeEffect;
end;
