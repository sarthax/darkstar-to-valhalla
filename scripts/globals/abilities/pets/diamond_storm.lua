---------------------------------------------------
-- Diamond Storm (Shiva Lv90 Blood Pact: Ward)
-- Sources: BG-Wiki (180s base duration, Evasion -25)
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
    local duration = 180 + bonusTime;

    if (target:addStatusEffect(EFFECT_EVASION_DOWN, 25, 0, duration)) then
        skill:setMsg(msgBasic.ENFEEB_IS);
    else
        skill:setMsg(msgBasic.NO_EFFECT);
    end
    return EFFECT_EVASION_DOWN;
end;
