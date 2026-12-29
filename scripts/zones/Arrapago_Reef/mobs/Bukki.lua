-----------------------------------
-- Area: Arrapago Reef
--   NM: Bukki
-- Ported from LSB ee1f794: Manafont hpp 10-50, TP 3000 at start, GIL_MAX -1,
-- low-HP switches to skill spam (BAKKA_LOW_HP approximated by disabling magic).
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
    mob:setMobMod(MOBMOD_GIL_MAX, -1);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    JobSpecialMix.config(mob, {
        specials = {
            { id = 691, hpp = math.random(10, 50) }, -- MANAFONT
        }
    });
    mob:setTP(3000);
    mob:SetMagicCastingEnabled(true);
    mob:setLocalVar("tp_spam", math.random(5, 15));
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
    local threshold = mob:getLocalVar("tp_spam");
    if (threshold > 0 and mob:getHPP() <= threshold) then
        mob:setLocalVar("tp_spam", 0);
        mob:SetMagicCastingEnabled(false);
        -- LSB: setMobSkillAttack(BAKKA_LOW_HP) — no DSP skill-list swap binding; keep melee TP spam
        mob:setMod(MOD_REGAIN, 500);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
