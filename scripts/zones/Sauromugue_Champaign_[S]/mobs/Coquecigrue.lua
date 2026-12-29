-----------------------------------
-- Area: Sauromugue Champaign [S]
--   NM: Coquecigrue
-- Ported from LSB ee1f794: petrify additional effect.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");
require("scripts/globals/utils");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local chance = 25;
    local resist = applyResistanceAddEffect(mob, target, ELE_EARTH, EFFECT_PETRIFICATION);
    if (math.random(0, 99) >= chance or resist <= 0.5) then
        return 0, 0, 0;
    end
    local duration = utils.clamp(math.floor(15 * resist), 1, 15);
    if (target:hasStatusEffect(EFFECT_PETRIFICATION) == false) then
        target:addStatusEffect(EFFECT_PETRIFICATION, 1, 0, duration);
    end
    return SUBEFFECT_PETRIFY, msgBasic.ADD_EFFECT_STATUS, EFFECT_PETRIFICATION;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    UpdateNMSpawnPoint(mob:getID());
    mob:setRespawnTime(math.random(7200, 7800)); -- LSB 7200-7800s
end;
