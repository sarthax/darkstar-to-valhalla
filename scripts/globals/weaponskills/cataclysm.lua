-----------------------------------
-- Cataclysm
-- Skill level: 290
-- Delivers an area attack that deals darkness elemental damage. Damage varies with TP.
-- Element: Dark
-- Skillchain Properties: Compression / Reverberation
-- Modifiers: STR:30% INT:30%
-- 100%TP    200%TP    300%TP
-- 2.75      4.00      5.00
-- Sources: LSB ee1f794 scripts/actions/weaponskills/cataclysm.lua (pre-Adoulin)
-----------------------------------
require("scripts/globals/magic");
require("scripts/globals/status");
require("scripts/globals/settings");
require("scripts/globals/weaponskills");
-----------------------------------

function onUseWeaponSkill(player, target, wsID, tp, primary, action, taChar)

    local params = {};
    params.ftp100 = 2.75; params.ftp200 = 4; params.ftp300 = 5;
    params.str_wsc = 0.3; params.dex_wsc = 0.0; params.vit_wsc = 0.0; params.agi_wsc = 0.0; params.int_wsc = 0.3; params.mnd_wsc = 0.0; params.chr_wsc = 0.0;
    params.ele = ELE_DARK;
    params.skill = SKILL_STF;
    params.includemab = true;

    if (USE_ADOULIN_WEAPON_SKILL_CHANGES == true) then
        params.ftp100 = 1.75; params.ftp200 = 3.75; params.ftp300 = 6.5;
    end

    local damage, criticalHit, tpHits, extraHits = doMagicWeaponskill(player, target, wsID, tp, primary, action, params);
    return tpHits, extraHits, criticalHit, damage;

end
