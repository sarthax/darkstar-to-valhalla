---------------------------------------------
-- Ultimate Terror
-- Family: Avatar (Diabolos) — AoE absorb attributes.
-- Source: LSB ee1f794 scripts/actions/mobskills/ultimate_terror.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/utils");
require("scripts/globals/msg");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local attributesDown = {
        EFFECT_STR_DOWN, EFFECT_DEX_DOWN, EFFECT_VIT_DOWN, EFFECT_AGI_DOWN,
        EFFECT_MND_DOWN, EFFECT_INT_DOWN, EFFECT_CHR_DOWN
    };
    local numToDrain = math.random(2, 6);
    local shuffled = utils.shuffle(attributesDown);
    local drained = 0;

    for i = 1, numToDrain do
        local msg = MobDrainAttribute(mob, target, shuffled[i], 15, 0, 60);
        if (msg == msgBasic.ATTR_DRAINED) then
            drained = drained + 1;
        end
    end

    if (drained > 0) then
        skill:setMsg(msgBasic.ATTR_DRAINED);
    else
        skill:setMsg(msgBasic.MISS);
    end
    return drained;
end;
