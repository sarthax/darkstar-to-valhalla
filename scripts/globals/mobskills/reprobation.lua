---------------------------------------------
--  Reprobation
--
--  Family: Ashtaerh the Gallvexed (Abyssea NM list 788 only; Kadraeth LSB row is commented)
--  Description: Dispels all buffs from targets in an area of effect, including food.
--  Type: Enfeebling
--  Utsusemi/Blink absorb: Dispels shadows
--  Notes: LSB ee1f794 id 1969 (anim 1333, caster sphere r7).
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
    local dispel = target:dispelAllStatusEffect(bit.bor(EFFECTFLAG_DISPELABLE, EFFECTFLAG_FOOD));
    local msg = msgBasic.NO_EFFECT;

    if (dispel > 0) then
        msg = msgBasic.DISAPPEAR_NUM;
    end

    skill:setMsg(msg);
    return dispel;
end;
