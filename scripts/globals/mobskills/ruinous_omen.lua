---------------------------------------------
-- Ruinous Omen
-- Family: Avatar (Diabolos) — % of current HP (45-90%), cannot KO.
-- Source: LSB ee1f794 / FFXIclopedia note in that script (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    -- Seed one HP% roll for this use (shared across AoE targets)
    mob:setLocalVar("ruinousOmenRoll", math.random(45, 90));
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local pct = mob:getLocalVar("ruinousOmenRoll");
    if (pct == 0) then
        pct = math.random(45, 90);
    end
    local currentHP = target:getHP();
    local damage = math.floor(currentHP * pct / 100);
    if (damage >= currentHP) then
        damage = math.max(0, currentHP - 1);
    end
    local dmg = MobFinalAdjustments(damage,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_DARK,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);
    return dmg;
end;
