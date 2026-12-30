-----------------------------------
-- Area: Bibiki Bay
--  Mob: Peerifool
-- Ported from LSB ee1f794 (One Good Deed?)
-- Skipped: silent STUN hold on spawn (unsupported effect table form)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if (target:hasStatusEffect(EFFECT_SLEEP_I) == true) then
        return 0, 0, 0;
    end
    local resist = applyResistanceAddEffect(mob, target, ELE_DARK, EFFECT_SLEEP_I);
    if (resist <= 0.5) then
        return 0, 0, 0;
    end
    local duration = math.floor(30 * resist);
    target:addStatusEffect(EFFECT_SLEEP_I, 1, 0, duration);
    return SUBEFFECT_SLEEP, msgBasic.ADD_EFFECT_STATUS, EFFECT_SLEEP_I;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
