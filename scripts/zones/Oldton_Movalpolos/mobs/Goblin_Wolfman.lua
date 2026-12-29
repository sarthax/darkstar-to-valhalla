-----------------------------------
-- Area: Oldton Movalpolos
--   NM: Goblin Wolfman
-- Ported from LSB ee1f794: MAGIC_COOL 75; Blood Weapon applies DELAYP -25.
-- Pool 1746 shared with SooLumatheAs — no pool UPDATE (cmb stays script-comment only).
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    JobSpecialMix.config(mob, {
        specials = {
            { id = 695, hpp = math.random(40, 60), cooldown = 7200 }, -- Blood Weapon
        },
    });
    mob:setMod(MOD_DELAYP, 0);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 75);
    mob:setLocalVar("bwActive", 0);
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
    -- Reset DELAYP when Blood Weapon wears off
    if (mob:getLocalVar("bwActive") == 1 and mob:hasStatusEffect(EFFECT_BLOOD_WEAPON) == false) then
        mob:setMod(MOD_DELAYP, 0);
        mob:setLocalVar("bwActive", 0);
    end
end;

-----------------------------------
-- onMobWeaponSkill
-----------------------------------

function onMobWeaponSkill(target, mob, skill)
    if (skill:getID() == 695) then -- Blood Weapon
        mob:setMod(MOD_DELAYP, -25);
        mob:setLocalVar("bwActive", 1);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
