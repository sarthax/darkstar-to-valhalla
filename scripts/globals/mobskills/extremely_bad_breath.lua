---------------------------------------------
--  Extremely Bad Breath
--
--  Description: Instant K.O. in caster AoE (SQL: 12' radial).
--  Notes: Misses when math.random(1,100) <= target MOD_DEATHRES (LSB ee1f794).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/msg");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    -- LIVE Abyssea lists need this; VW_DEADLINE gate removed (batch 18).
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    if (math.random(1, 100) <= target:getMod(MOD_DEATHRES)) then
        skill:setMsg(msgBasic.MISS);
        return 0;
    end

    target:setHP(0);
    return 0;
end;
