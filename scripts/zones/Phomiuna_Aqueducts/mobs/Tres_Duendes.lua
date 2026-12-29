-----------------------------------
-- Area: Phomiuna Aqueducts
--   NM: Tres Duendes
-- Ported from LSB ee1f794: form changes every 60s; reset on disengage.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    mob:setLocalVar("nextFormShiftTime", os.time() + 60);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    local nextShift = mob:getLocalVar("nextFormShiftTime");
    if (os.time() <= nextShift) then
        return;
    end

    mob:setLocalVar("nextFormShiftTime", os.time() + 60);
    local form = mob:AnimationSub();

    local bonus, delay, animSub, tripleAtk;
    if (form == 12 or form == 13) then
        if (math.random(1, 2) == 1) then
            -- vertical: 100% triple attack
            bonus, delay, animSub, tripleAtk = 0, 475, 15, 100;
        else
            -- horizontal: slower/stronger
            bonus, delay, animSub, tripleAtk = 22, 460, 14, 0;
        end
    else
        -- normal bats
        bonus, delay, animSub, tripleAtk = 0, 240, 13, 0;
    end

    mob:AnimationSub(animSub);
    mob:setDelay(delay);
    mob:setMod(MOD_TRIPLE_ATTACK, tripleAtk);
    -- bonus maps to LSB BASE_DAMAGE_MODIFIER — no DSP mobmod; skipped
end;

-----------------------------------
-- onMobDisengage
-----------------------------------

function onMobDisengage(mob)
    mob:AnimationSub(13);
    mob:setDelay(240);
    mob:setMod(MOD_TRIPLE_ATTACK, 0);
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
    mob:setRespawnTime(math.random(75600, 86400)); -- LSB 75600-86400s
end;
