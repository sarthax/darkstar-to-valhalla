-----------------------------------
-- Area: Carpenters Landing
--   NM: Bullheaded Grosvez
-- Ported from LSB ee1f794: second Hundred Fists; Slam Dunk / Shoulder Attack repeats.
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

local SLAM_DUNK = 607;
local SHOULDER_ATTACK = 606;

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
            { id = 690 }, -- Hundred Fists (default hpp/cooldown)
            { id = 690, cooldown = 390, hpp = math.random(75, 85) }, -- second HF
        },
    });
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
    if (mob:getLocalVar("takeABreather") > 0 and mob:getLocalVar("takeABreather") < os.time()) then
        mob:setLocalVar("takeABreather", 0);
        -- resume after breather (auto-attacks were paused via timer path)
    end
end;

-----------------------------------
-- onMobWeaponSkill
-----------------------------------

function onMobWeaponSkill(target, mob, skill)
    local skillId = skill:getID();

    if (skillId == SLAM_DUNK) then
        local repeats = mob:getLocalVar("slamDunkRepeats");
        if (repeats < 2) then
            mob:useMobAbility(SLAM_DUNK);
            mob:setLocalVar("slamDunkRepeats", repeats + 1);
        else
            mob:setLocalVar("slamDunkRepeats", 0);
            mob:setLocalVar("takeABreather", os.time() + 15);
        end
    elseif (skillId == SHOULDER_ATTACK) then
        local repeats = mob:getLocalVar("shoulderRepeats");
        if (repeats < 2) then
            mob:useMobAbility(SHOULDER_ATTACK);
            mob:setLocalVar("shoulderRepeats", repeats + 1);
        else
            mob:setLocalVar("shoulderRepeats", 0);
            mob:setLocalVar("takeABreather", os.time() + 15);
        end
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
