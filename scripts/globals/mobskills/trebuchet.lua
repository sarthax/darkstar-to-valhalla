---------------------------------------------
--  Trebuchet
--
--  Description: Ranged attack (target-centred AoE via SQL).
--  Notes: Kickback — MobRangedMove, fixed dmgmod 3.0, 3 shadows, no enmity reset.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");

function onMobSkillCheck(target,mob,skill)
    -- LIVE Abyssea lists need this; VW_DEADLINE gate removed (batch 18).
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local info = MobRangedMove(mob, target, skill, 1, 1, 3.0, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_RANGED, MOBPARAM_BLUNT, MOBPARAM_3_SHADOW);
    target:delHP(dmg);
    return dmg;
end;
