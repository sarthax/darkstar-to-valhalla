---------------------------------------------
--  Immortal Shield
--
--  Family: Soulflayer (list 233) / MahjlaefThePai (311) / Ashtaerh (788)
--  Description: Grants a Magic Shield effect for a time.
--  Type: Enhancing
--  Utsusemi/Blink absorb: N/A
--  Range: Self
--  Notes: LSB ee1f794 id 1965 (anim 1329, self). Kadraeth list 920 left
--         commented -- LSB abyssea_vunkerl row is commented.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local typeEffect = EFFECT_MAGIC_SHIELD;

    skill:setMsg(MobBuffMove(mob, typeEffect, 1, 0, 60));

    return typeEffect;
end;
