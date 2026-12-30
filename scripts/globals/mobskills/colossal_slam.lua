---------------------------------------------
--  Colossal Slam
--
--  Family: Gigas
--  Description: AoE physical blunt damage; additional effect Curse II.
--  Notes: LSB ee1f794 — fTP 3.0, 3 shadows, Curse II 30s.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 1;
    local accmod = 1;
    local dmgmod = 3.0;
    local info = MobPhysicalMove(mob, target, skill, numhits, accmod, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_BLUNT, MOBPARAM_3_SHADOW);

    MobPhysicalStatusEffectMove(mob, target, skill, EFFECT_CURSE_II, 0, 0, 30);

    target:delHP(dmg);
    return dmg;
end;
