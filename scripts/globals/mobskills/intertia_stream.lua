---------------------------------------------
-- Inertia Stream (SQL name intertia_stream — do not rename; script lookup uses mob_skills.name)
-- Family: Chariot
-- Source: LSB ee1f794 scripts/actions/mobskills/inertia_stream.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = 1;
    local info = MobMagicalMove(mob,target,skill,(mob:getMainLvl()+2)*6,ELE_LIGHT,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_LIGHT,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);
    MobStatusEffectMove(mob, target, EFFECT_BIND, 1, 0, 30);
    return dmg;
end;
