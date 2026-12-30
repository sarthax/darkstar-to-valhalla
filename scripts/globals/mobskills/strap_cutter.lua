---------------------------------------------
--  Strap Cutter
--
--  Family: Cheese Hoarder Gigiroon (ToAU NM list 288 only)
--  Description: Removes and disables several random equipment slots.
--  Type: Enfeebling
--  Utsusemi/Blink absorb: N/A
--  Range: Single target (LSB range 20)
--  Notes: LSB ee1f794 id 2359 (anim 1201). DSP port uses getEquipID
--         (no hasSlotEquipped) + unequipItem + ENCUMBRANCE_I.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/msg");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    if (not target:isPC()) then
        skill:setMsg(msgBasic.NO_EFFECT);
        return 0;
    end

    local slots = {};
    for slot = SLOT_MAIN, SLOT_BACK do
        table.insert(slots, slot);
    end

    -- Fisher-Yates shuffle
    for i = #slots, 2, -1 do
        local j = math.random(1, i);
        slots[i], slots[j] = slots[j], slots[i];
    end

    local total = math.random(3, 5);
    local amount = 0;
    local power = 0;

    for _, slot in ipairs(slots) do
        if (target:getEquipID(slot) ~= 0) then
            target:unequipItem(slot);
            if (slot == SLOT_MAIN) then
                target:unequipItem(SLOT_SUB);
            end

            power = bit.bor(power, bit.lshift(1, slot));
            amount = amount + 1;
            if (amount >= total) then
                break;
            end
        end
    end

    if (amount == 0) then
        skill:setMsg(msgBasic.NO_EFFECT);
        return 0;
    end

    local encumbrance = target:getStatusEffect(EFFECT_ENCUMBRANCE_I);
    if (encumbrance ~= nil) then
        power = bit.bor(encumbrance:getPower(), power);
        target:delStatusEffectSilent(EFFECT_ENCUMBRANCE_I);
    end

    target:addStatusEffect(EFFECT_ENCUMBRANCE_I, power, 0, 60);
    skill:setMsg(msgBasic.USES);

    return EFFECT_ENCUMBRANCE_I;
end;
