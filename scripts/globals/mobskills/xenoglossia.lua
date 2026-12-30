---------------------------------------------
--  Xenoglossia
--
--  Family: Dextrose / Guimauve (Abyssea flan NM list 299)
--  Description: Prepares next spell for instant casting.
--  Type: Enhancing
--  Utsusemi/Blink absorb: N/A
--  Range: Self
--  Notes: LSB ee1f794 id 1823 (anim 1285, self). Port uses
--         EFFECT_SPONTANEITY (UFASTCAST 150, clears on MAGIC_BEGIN).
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
    -- EFFECT_SPONTANEITY mirrors LSB UFASTCAST+MAGIC_START cleanup
    if (mob:addStatusEffect(EFFECT_SPONTANEITY, 1, 0, 60)) then
        skill:setMsg(msgBasic.USES);
    else
        skill:setMsg(msgBasic.NO_EFFECT);
    end

    return EFFECT_SPONTANEITY;
end;
