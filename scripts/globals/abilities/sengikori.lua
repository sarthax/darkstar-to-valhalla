-----------------------------------
-- Ability: Sengikori
-- Grants a bonus to skillchains and magic bursts initiated by your next weapon skill.
-- Obtained: Samurai Level 77
-- Recast Time: 3:00
-- Duration: 1:00 or until next Weapon Skill
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");

-----------------------------------
-- onAbilityCheck
-----------------------------------

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

-----------------------------------
-- onUseAbility
-----------------------------------

function onUseAbility(player,target,ability)
    -- Power 25: skillchain/MB bonus percent (engine consumption of effect not fully wired in DSP).
    player:addStatusEffect(EFFECT_SENGIKORI,25,0,60);
    return EFFECT_SENGIKORI;
end;
