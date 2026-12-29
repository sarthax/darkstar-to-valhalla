---------------------------------------------
-- Rolling Thunder
-- Family: Avatar (Ramuh)
-- Source: DSP scripts/globals/abilities/pets/rolling_thunder.lua + LSB ee1f794 pets (adapted to mobskill API)
-- Note: mob duration fixed at 120s; potency from target level skill cap (same formula as DSP pet).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/utils");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local duration = 120;
    local magicskill = utils.getSkillLvl(1, target:getMainLvl());
    local potency = 3 + ((6 * magicskill) / 100);
    if (magicskill > 200) then
        potency = 5 + ((5 * magicskill) / 100);
    end

    local typeEffect = EFFECT_ENTHUNDER;
    skill:setMsg(MobBuffMove(target, typeEffect, potency, 0, duration));
    return typeEffect;
end;
