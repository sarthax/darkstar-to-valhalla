-----------------------------------
-- Area: Konschtat Highlands
--   NM: Bendigeit Vran
-- Ported from LSB ee1f794: evasion-down additional effect; night+new-moon roam despawn.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
end;

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    local hour = VanadielHour();
    if ((hour >= 5 and hour < 17) or VanadielMoonPhase() > 5) then
        DespawnMob(mob:getID());
    end
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1, 100) > 50) or (target:hasStatusEffect(EFFECT_EVASION_DOWN) == true)) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_EVASION_DOWN, 25, 0, 60);
    return SUBEFFECT_EVASION_DOWN, msgBasic.ADD_EFFECT_STATUS, EFFECT_EVASION_DOWN;
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    -- 13 vanadiel hours (~144s each) — avoid double-spawn same night
    mob:setLocalVar("cooldown", os.time() + (144 * 13));
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
