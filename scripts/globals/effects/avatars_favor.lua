-----------------------------------
--
-- EFFECT_AVATARS_FAVOR
-- Mirrors LandSandBoat scripts/effects/avatars_favor.lua & scripts/globals/avatars_favor.lua
--
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/pets");
-----------------------------------

local skillLevels =
{
    [1] = 317,
    [2] = 381,
    [3] = 445,
    [4] = 509,
    [5] = 573,
    [6] = 637,
    [7] = 670,
};

local avatarsFavorEffect =
{
    [PET_CARBUNCLE] = { effect = EFFECT_CARBUNCLE_S_FAVOR, scaling = { 12, 14, 16, 18, 20, 22, 24, 26, 27, 28, 29 } },
    [PET_FENRIR]    = { effect = EFFECT_FENRIR_S_FAVOR,    scaling = {  1,  2,  3,  4,  5,  6,  7,  8,  9, 10, 12 } },
    [PET_IFRIT]     = { effect = EFFECT_IFRIT_S_FAVOR,     scaling = { 12, 15, 18, 21, 24, 24, 24, 24, 24, 24, 24 } },
    [PET_TITAN]     = { effect = EFFECT_TITAN_S_FAVOR,     scaling = { 57, 62, 67, 72, 77, 82, 87, 92, 97, 102, 107 } },
    [PET_LEVIATHAN] = { effect = EFFECT_LEVIATHAN_S_FAVOR, scaling = { 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42 } },
    [PET_GARUDA]    = { effect = EFFECT_GARUDA_S_FAVOR,    scaling = { 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42 } },
    [PET_SHIVA]     = { effect = EFFECT_SHIVA_S_FAVOR,     scaling = { 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45 } },
    [PET_RAMUH]     = { effect = EFFECT_RAMUH_S_FAVOR,     scaling = { 12, 14, 16, 18, 19, 21, 21, 22, 23, 23, 24 } },
    [PET_DIABOLOS]  = { effect = EFFECT_DIABOLOS_S_FAVOR,  scaling = {  3,  4,  4,  5,  5,  5,  6,  7,  7,  8,  8 } },
};

local function applyAvatarsFavorAuraToPet(target, effect)
    local pet = target:getPet();
    if (pet == nil) then
        return;
    end
    local entry = avatarsFavorEffect[pet:getPetID()];
    if (entry == nil) then
        return;
    end
    local tier = effect:getPower();
    if (tier < 1) then
        tier = 1;
    elseif (tier > #entry.scaling) then
        tier = #entry.scaling;
    end
    local power = entry.scaling[tier];
    pet:addStatusEffectEx(entry.effect, entry.effect, power, 3, 15, entry.effect, power, 0);
    local aura = pet:getStatusEffect(entry.effect);
    if (aura ~= nil) then
        aura:setFlag(EFFECTFLAG_AURA + EFFECTFLAG_NO_LOSS_MESSAGE);
    end
end

local function applyAvatarsFavorDebuffsToPet(target)
    local pet = target:getPet();
    if (pet == nil) then
        return;
    end
    if (avatarsFavorEffect[pet:getPetID()] == nil) then
        return;
    end
    if (pet:getLocalVar("avatarsFavorDebuff") == 0) then
        pet:setLocalVar("avatarsFavorDebuff", 1);
        pet:delMod(MOD_MATT, 20);
        pet:delMod(MOD_ATTP, 20);
        pet:delMod(MOD_ACC, 10);
        pet:delMod(MOD_DEFP, 10);
    end
end

local function removeAvatarsFavorDebuffsFromPet(target)
    local pet = target:getPet();
    if (pet == nil) then
        return;
    end
    if (avatarsFavorEffect[pet:getPetID()] == nil) then
        return;
    end
    if (pet:getLocalVar("avatarsFavorDebuff") == 1) then
        pet:setLocalVar("avatarsFavorDebuff", 0);
        pet:addMod(MOD_MATT, 20);
        pet:addMod(MOD_ATTP, 20);
        pet:addMod(MOD_ACC, 10);
        pet:addMod(MOD_DEFP, 10);
    end
end

local function removeAvatarsFavorAuraFromPet(target)
    local pet = target:getPet();
    if (pet == nil) then
        return;
    end
    local entry = avatarsFavorEffect[pet:getPetID()];
    if (entry == nil) then
        return;
    end
    if (pet:hasStatusEffect(entry.effect)) then
        pet:delStatusEffect(entry.effect);
    end
    removeAvatarsFavorDebuffsFromPet(target);
end

function onEffectGain(target, effect)
    applyAvatarsFavorAuraToPet(target, effect);
    applyAvatarsFavorDebuffsToPet(target);
end;

function onEffectTick(target, effect)
    if (effect:getPower() <= 11) then
        effect:setPower(effect:getPower() + 1);
    end

    local summoningSkill = target:getSkillLevel(SKILL_SUM);
    for i = 1, 7 do
        if (summoningSkill <= skillLevels[i] and effect:getPower() > i) then
            effect:setPower(i);
            break;
        elseif (summoningSkill > 670 and effect:getPower() > 7) then
            effect:setPower(7);
        end
    end

    applyAvatarsFavorAuraToPet(target, effect);
end;

function onEffectLose(target, effect)
    removeAvatarsFavorAuraFromPet(target);
end;
