-----------------------------------
-- Ability: Sepulcher
-- Lowers accuracy, evasion, magic accuracy, magic evasion, and TP gain for undead enemies.
-- Obtained: Paladin Level 87
-- Recast Time: 5:00
-- Duration: 3:00
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    if (target:getSystem() ~= SYSTEM_UNDEAD) then
        return msgBasic.CANNOT_ON_THAT_TARG,0;
    end
    return 0,0;
end;

function onUseAbility(player,target,ability)
    local power = 20;
    local duration = 180;
    target:addStatusEffect(EFFECT_SEPULCHER,power,0,duration);
    return EFFECT_SEPULCHER;
end;
