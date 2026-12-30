---------------------------------------------
--  Bloody Caress
--
--  Family: Rafflesia
--  Description: Delivers a threefold attack. Additional Effect: Drain.
--  Type: Physical
--  Utsusemi/Blink absorb: 3 shadows
--  Notes: LSB ee1f794 id 2167; 3 hits, fTP 1.0, slash, HP drain.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local numhits = 3;
    local accmod = 1;
    local dmgmod = 1;
    local info = MobPhysicalMove(mob, target, skill, numhits, accmod, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_SLASH, info.hitslanded);
    skill:setMsg(MobPhysicalDrainMove(mob, target, skill, MOBDRAIN_HP, dmg));
    return dmg;
end;
