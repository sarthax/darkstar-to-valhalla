---------------------------------------------------
-- Tidal Roar (Leviathan Lv84 Blood Pact: Ward)
-- Sources: LSB ee1f794 tidal_roar.lua & BG-Wiki (90s base duration, 25% Attack Down)
---------------------------------------------------
require("scripts/globals/monstertpmoves");
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/utils");
require("scripts/globals/msg");

function onAbilityCheck(player, target, ability)
    return 0,0;
end;

function onPetAbility(target, pet, skill, summoner)
    local bonusTime = utils.clamp(summoner:getSkillLevel(SKILL_SUM) - 300, 0, 200);
    local duration = 90 + bonusTime;

    if (target:addStatusEffect(EFFECT_ATTACK_DOWN, 25, 0, duration)) then
        skill:setMsg(msgBasic.ENFEEB_IS);
    else
        skill:setMsg(msgBasic.NO_EFFECT);
    end
    return EFFECT_ATTACK_DOWN;
end;
