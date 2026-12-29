---------------------------------------------------
-- Inferno Howl (Ifrit Lv88 Blood Pact: Ward)
-- Sources: BG-Wiki (60s base duration, Enfire power = 20 + floor((Skill - 300) / 10))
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
    local sumSkill = summoner:getSkillLevel(SKILL_SUM);
    local bonusTime = utils.clamp(sumSkill - 300, 0, 200);
    local duration = 60 + bonusTime;
    local power = 20 + math.floor(math.max(0, sumSkill - 300) / 10);

    target:addStatusEffect(EFFECT_ENFIRE, power, 0, duration);
    skill:setMsg(msgBasic.BUFF);
    return EFFECT_ENFIRE;
end;
