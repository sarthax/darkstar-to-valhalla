---------------------------------------------
--  Frog Song
--
--  Family: Poroggo (list 196) / Poroggo Dom Juan (Abyssea NM list 827)
--  Description: Charms target and transforms them into a frog.
--  Type: Enfeebling
--  Utsusemi/Blink absorb: Ignores shadows
--  Notes: LSB ee1f794 id 1957 (anim 1359). Costume power 1812 from LSB script.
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
    local typeEffect = EFFECT_CHARM_I;
    local power = 0;

    if (not target:isPC()) then
        skill:setMsg(msgBasic.MISS);
        return typeEffect;
    end;

    local msg = MobStatusEffectMove(mob, target, typeEffect, power, 3, 60);
    if (msg == msgBasic.ENFEEB_IS) then
        mob:charm(target);
        target:addStatusEffect(EFFECT_COSTUME, 1812, 0, 60);
    end;

    skill:setMsg(msg);
    return typeEffect;
end;
