-----------------------------------
-- Energy Steal
-- Dagger weapon skill
-- Skill Level: 150
-- Steals MP. Amount stolen varies with TP.
-- Will not drain MP from undead.
-- Element: Dark
-- Modifiers: None (skill-based)
-- 100%TP    200%TP    300%TP
-- 1.00      1.50      2.00
--
-- Values from LSB ee1f794 modules/era/lua/actions/weaponskills/dagger.lua
-- (pre-Adoulin; Valhalla USE_ADOULIN_WEAPON_SKILL_CHANGES=false).
-----------------------------------

require("scripts/globals/magic");
require("scripts/globals/status");
require("scripts/globals/settings");
require("scripts/globals/weaponskills");
require("scripts/globals/msg");

-----------------------------------

function onUseWeaponSkill(player, target, wsID, tp, primary, action, taChar)
    local skill = player:getSkillLevel(SKILL_DAG);
    local ftp = fTP(math.min(tp, 3000), 1.00, 1.50, 2.00);
    local mpRestored = math.floor(math.floor(skill * 0.11) * ftp);

    if (target:isUndead()) then
        mpRestored = 0;
    else
        local resistanceRate = applyResistanceAbility(player, target, ELE_DARK, SKILL_DAG, 0);
        mpRestored = math.floor(mpRestored * resistanceRate);

        if (target:getMP() < mpRestored) then
            mpRestored = target:getMP();
        end

        target:delMP(mpRestored);
        mpRestored = player:addMP(mpRestored);
    end

    action:messageID(target:getID(), msgBasic.DRAIN_MP);
    action:param(target:getID(), mpRestored);
    return 1, 0, false, mpRestored;
end
