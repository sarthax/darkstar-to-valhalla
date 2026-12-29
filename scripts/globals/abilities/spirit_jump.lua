-----------------------------------
-- Ability: Spirit Jump
-- Delivers a short jumping attack on a targeted enemy which suppresses enmity.
-- Effect enhanced when wyvern is present (+25% ATK, 2x TP, forced crit).
-- Obtained: Dragoon Level 77
-- Recast Time: 1:00
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/weaponskills");
require("scripts/globals/msg");
-----------------------------------

function onAbilityCheck(player, target, ability)
    return 0, 0;
end;

function onUseAbility(player, target, ability, action)
    local params = {};
    params.numHits = 1;
    -- Per LSB dragoon.lua: Spirit Jump does NOT get the VIT/256 bonus (only Jump does)
    params.ftp100 = 1.0; params.ftp200 = 1.0; params.ftp300 = 1.0;
    params.str_wsc = 0.0; params.dex_wsc = 0.0; params.vit_wsc = 0.0; params.agi_wsc = 0.0;
    params.int_wsc = 0.0; params.mnd_wsc = 0.0; params.chr_wsc = 0.0;
    params.crit100 = 0.0; params.crit200 = 0.0; params.crit300 = 0.0;
    params.canCrit = true;
    params.acc100 = 0.0; params.acc200 = 0.0; params.acc300 = 0.0;
    params.atkmulti = (player:getMod(MOD_JUMP_ATT_BONUS) + 100) / 100;
    params.bonusTP = player:getMod(MOD_JUMP_TP_BONUS);

    local wyvern = player:getPet();
    local hasWyvern = (wyvern ~= nil and player:getPetID() == PET_WYVERN);
    if (hasWyvern) then
        params.atkmulti = params.atkmulti + 0.25;
        params.crit100 = 1.0; params.crit200 = 1.0; params.crit300 = 1.0;
    elseif (player:getMod(MOD_FORCE_JUMP_CRIT) > 0) then
        params.crit100 = 1.0; params.crit200 = 1.0; params.crit300 = 1.0;
    end

    local tpBefore = player:getTP();
    local taChar = player:getTrickAttackChar(target);
    local damage, criticalHit, tpHits, extraHits = doPhysicalWeaponskill(player, target, 0, 0, true, action, taChar, params);

    if (tpHits + extraHits > 0) then
        -- 2x TP multiplier when wyvern is present (per LSB dragoon.lua:534)
        if (hasWyvern) then
            local tpGained = player:getTP() - tpBefore;
            if (tpGained > 0) then
                player:addTP(tpGained);
            end
        end
        if (criticalHit) then
            action:speceffect(target:getID(), 38);
        end
        action:speceffect(target:getID(), 32);
    else
        ability:setMsg(msgBasic.USES_BUT_MISSES);
        action:speceffect(target:getID(), 0);
    end

    return damage;
end;
