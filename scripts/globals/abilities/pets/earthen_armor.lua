---------------------------------------------------
-- Earthen Armor (Titan Lv82 Blood Pact: Ward)
-- Sources: BG-Wiki (60s base duration, reduces single hits > 75% max HP by 45%)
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
    local duration = 60 + bonusTime;

    target:addStatusEffect(EFFECT_EARTHEN_ARMOR, 45, 0, duration);
    skill:setMsg(msgBasic.BUFF);
    return EFFECT_EARTHEN_ARMOR;
end;
