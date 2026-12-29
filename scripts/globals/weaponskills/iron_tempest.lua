-----------------------------------
-- Iron Tempest
-- Great Axe weapon skill
-- Skill Level: 40
-- Delivers a single-hit attack. Damage varies with TP.
-- Will stack with Sneak Attack.
-- Aligned with the Soil Gorget.
-- Aligned with the Soil Belt.
-- Element: None
-- Modifiers: STR:30% (Adoulin STR:60%)
-- Attack multiplier varies with TP (LSB ee1f794 atkVaries 1.0 / 2.0 / 3.5)
-- 100%TP    200%TP    300%TP
-- 1.00      1.00      1.00  (fTP); atk ×1 / ×2 / ×3.5
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/settings");
require("scripts/globals/weaponskills");
-----------------------------------

function onUseWeaponSkill(player, target, wsID, tp, primary, action, taChar)

    local params = {};
    params.numHits = 1;
    params.ftp100 = 1; params.ftp200 = 1; params.ftp300 = 1;
    params.str_wsc = 0.3; params.dex_wsc = 0.0; params.vit_wsc = 0.0; params.agi_wsc = 0.0; params.int_wsc = 0.0; params.mnd_wsc = 0.0; params.chr_wsc = 0.0;
    params.crit100 = 0.0; params.crit200 = 0.0; params.crit300 = 0.0;
    params.canCrit = false;
    params.acc100 = 0.0; params.acc200= 0.0; params.acc300= 0.0;
    -- DSP has no atk100/200/300; interpolate like requiescat's TP atk formula
    if (tp <= 2000) then
        params.atkmulti = 1.0 + (tp - 1000) / 1000;      -- 1.0 → 2.0
    else
        params.atkmulti = 2.0 + 1.5 * (tp - 2000) / 1000; -- 2.0 → 3.5
    end

    if (USE_ADOULIN_WEAPON_SKILL_CHANGES == true) then
        params.str_wsc = 0.6;
        -- LSB Adoulin only raises STR WSC; atkVaries stays 1/2/3.5
    end

    local damage, criticalHit, tpHits, extraHits = doPhysicalWeaponskill(player, target, wsID, tp, primary, action, taChar, params);
    return tpHits, extraHits, criticalHit, damage;

end
