---------------------------------------------
-- Cackle
-- Family: Dvergr — AoE Magic Atk/Acc/Def Down.
-- Source: LSB ee1f794 scripts/actions/mobskills/cackle.lua (adapted to DSP API)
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
    local typeEffects = { EFFECT_MAGIC_ATK_DOWN, EFFECT_MAGIC_ACC_DOWN, EFFECT_MAGIC_DEF_DOWN };
    local duration = 60;
    local power = 50;
    local returnResult = 0;
    skill:setMsg(msgBasic.NO_EFFECT);
    for _, typeEffect in ipairs(typeEffects) do
        if (not target:hasStatusEffect(typeEffect)) then
            local msg = MobStatusEffectMove(mob, target, typeEffect, power, 0, duration);
            if (skill:getMsg() == msgBasic.NO_EFFECT and msg == msgBasic.ENFEEB_IS) then
                skill:setMsg(msgBasic.ENFEEB);
                returnResult = typeEffect;
            end
        end
    end
    return returnResult;
end;
