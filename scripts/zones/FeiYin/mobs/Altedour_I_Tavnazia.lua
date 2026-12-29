-----------------------------------
-- Area: FeiYin
--   NM: Altedour I Tavnazia
-- Ported from LSB ee1f794: MP drain additional effect.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMod(MOD_UDMGMAGIC, -5000); -- LSB ee1f794
    mob:setMod(MOD_STORETP, 140);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    JobSpecialMix.onEngage(mob);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    JobSpecialMix.onFight(mob, target);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local chance = 5;
    if (math.random(0, 99) >= chance) then
        return 0, 0, 0;
    end
    local mp = math.random(50, 200);
    if (target:getMP() < mp) then
        mp = target:getMP();
    end
    if (mp == 0) then
        return 0, 0, 0;
    end
    target:delMP(mp);
    mob:addMP(mp);
    return SUBEFFECT_MP_DRAIN, msgBasic.ADD_EFFECT_MP_DRAIN, mp;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
