---------------------------------------------
-- Damsel Memento
-- Family: Monoceros — self heal 5% max HP + erase debuffs.
-- Source: LSB ee1f794 scripts/actions/mobskills/damsel_memento.lua (adapted to DSP API)
-- Horn regen sequence lives in LSB darkixion mob script — not ported here.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/msg");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    -- LSB: ~5% chance to allow (weighting stand-in)
    if (math.random(1, 100) <= 5) then
        return 0;
    end
    return 1;
end;

function onMobWeaponSkill(target, mob, skill)
    mob:delStatusEffectsByFlag(EFFECTFLAG_WALTZABLE);
    mob:delStatusEffectsByFlag(EFFECTFLAG_ERASABLE);
    local heal = math.floor(mob:getMaxHP() * 0.05);
    skill:setMsg(msgBasic.SELF_HEAL);
    return MobHealMove(mob, heal);
end;
