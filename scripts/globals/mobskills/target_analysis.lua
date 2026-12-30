---------------------------------------------
--  Target Analysis
--
--  Family: Biotechnological Weapons (Omega / Proto-Omega)
--  Description: AoE absorb-all attributes with randomness.
--  Type: Magical / Status
--  Notes: LSB ee1f794 id 1536. Each of 7 attrs has ~40% chance to drain.
--         Power = floor(mainLvl * 0.3) - 5; tick 3; duration 60.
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
    local attributesDown = {
        EFFECT_STR_DOWN,
        EFFECT_DEX_DOWN,
        EFFECT_VIT_DOWN,
        EFFECT_AGI_DOWN,
        EFFECT_MND_DOWN,
        EFFECT_INT_DOWN,
        EFFECT_CHR_DOWN,
    };

    local power = math.floor(mob:getMainLvl() * 0.3) - 5;
    if (power < 1) then
        power = 1;
    end

    local drained = 0;
    for i = 1, #attributesDown do
        if (math.random(0, 100) < 40) then
            if (MobDrainAttribute(mob, target, attributesDown[i], power, 3, 60) == msgBasic.ATTR_DRAINED) then
                drained = drained + 1;
            end
        end
    end

    if (drained > 0) then
        skill:setMsg(msgBasic.ATTR_DRAINED);
    else
        skill:setMsg(msgBasic.MISS);
    end

    return drained;
end;
