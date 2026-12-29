-----------------------------------
-- Area: La Vaule [S]
--   NM: Draketrader Zlodgodd (spawn name DraketraderZlo)
-- Ported from LSB ee1f794: REGAIN 400; ATT +100 only at <=50% HP;
-- Long Jump (skill 1064) via onMobWeaponSkill triple-jump chain.
-----------------------------------
require("scripts/globals/status");

local LONG_JUMP = 1064; -- sql/mob_skills.sql jump

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_REGAIN, 400);
    mob:setLocalVar("rage", 0);
    mob:setLocalVar("reuseMobskill", 0);
end;

-----------------------------------
-- onMobWeaponSkill
-----------------------------------

function onMobWeaponSkill(mob, target, skill)
    local skillId = skill:getID();
    local mobHPP = mob:getHPP();
    local reuse = mob:getLocalVar("reuseMobskill");

    if (skillId == LONG_JUMP) then
        mob:setLocalVar("reuseMobskill", 0);
    else
        if ((mobHPP > 50 and reuse < 1)
            or (mobHPP <= 50 and reuse < 5)
            or (mobHPP < 40 and reuse < 6)
            or (mobHPP < 30 and reuse < 7)
            or (mobHPP < 20 and reuse < 8)
            or (mobHPP < 10 and reuse < 9)) then
            mob:setTP(3000);
        else
            mob:useMobAbility(LONG_JUMP);
        end
        mob:setLocalVar("reuseMobskill", reuse + 1);
    end

    if (mobHPP <= 50 and mob:getLocalVar("rage") ~= 1) then
        mob:setLocalVar("rage", 1);
        mob:addMod(MOD_ATT, 100);
    end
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
    mob:setRespawnTime(math.random(7200, 18000)); -- LSB 7200-18000s
end;
