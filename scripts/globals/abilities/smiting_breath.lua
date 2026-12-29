-----------------------------------
-- Ability: Smiting Breath
-- Orders the wyvern to attack with its elemental breath.
-- Obtained: Dragoon Level 90
-- Recast Time: 1:00
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/pets");
require("scripts/globals/msg");
-----------------------------------

function onAbilityCheck(player, target, ability)
    local pet = player:getPet();
    if (pet == nil or player:getPetID() ~= PET_WYVERN) then
        return msgBasic.REQUIRES_A_PET, 0;
    end
    return 0, 0;
end;

function onUseAbility(player, target, ability, action)
    local wyvern = player:getPet();
    if (wyvern == nil) then
        return 0;
    end

    -- Per LSB dragoon.lua:755 pickAndUseDamageBreath: lowest resistance wins, Flame Breath default on ties
    local breathList = { 630, 631, 632, 633, 634, 635 }; -- flame, frost, gust, sand, lightning, hydro
    local resistMods = { MOD_FIRE_RES_RANK, MOD_ICE_RES_RANK, MOD_WIND_RES_RANK, MOD_EARTH_RES_RANK, MOD_THUNDER_RES_RANK, MOD_WATER_RES_RANK };
    local breathToUse = breathList[1];
    local lowestRes = target:getMod(resistMods[1]);

    for i = 2, #breathList do
        local res = target:getMod(resistMods[i]);
        if (res < lowestRes) then
            lowestRes = res;
            breathToUse = breathList[i];
        end
    end

    wyvern:useJobAbility(breathToUse, target);
    return 0;
end;
