-----------------------------------
-- Area: La Vaule [S]
--   NM: Shatterskull Mippdapp (spawn name ShatterskullMi)
-- Ported from LSB ee1f794 gnole mixin: roam 300s, fight 60s transform
-----------------------------------

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setLocalVar("transformTime", os.time());
end;

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    local transformTime = mob:getLocalVar("transformTime");
    if (os.time() - transformTime >= 300) then
        mob:AnimationSub((mob:AnimationSub() + 1) % 2);
        mob:setLocalVar("transformTime", os.time());
    end
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    -- LSB gnole COMBAT_TICK: transform every 60s
    local transformTime = mob:getLocalVar("transformTime");
    if (os.time() - transformTime >= 60) then
        mob:AnimationSub((mob:AnimationSub() + 1) % 2);
        mob:setLocalVar("transformTime", os.time());
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
