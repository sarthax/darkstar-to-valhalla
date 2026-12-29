---------------------------------------------
-- Dream Shroud
-- Family: Avatar (Diabolos) — Magic Atk/Def boost scaled by Vana hour.
-- Source: LSB ee1f794 + DSP pets/dream_shroud.lua
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local hour = VanadielHour();
    local buffvalue = math.abs(12 - hour) + 1;
    mob:delStatusEffect(EFFECT_MAGIC_ATK_BOOST);
    mob:delStatusEffect(EFFECT_MAGIC_DEF_BOOST);
    MobBuffMove(mob, EFFECT_MAGIC_ATK_BOOST, buffvalue, 0, 180);
    skill:setMsg(MobBuffMove(mob, EFFECT_MAGIC_DEF_BOOST, 14 - buffvalue, 0, 180));
    return EFFECT_MAGIC_ATK_BOOST;
end;
