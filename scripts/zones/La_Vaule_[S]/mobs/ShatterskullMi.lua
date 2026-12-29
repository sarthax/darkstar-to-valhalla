-----------------------------------
-- Area: La Vaule [S]
--   NM: Shatterskull Mippdapp (spawn name ShatterskullMi)
-- Ported from LSB ee1f794 gnole transform via Valhalla Fusty_Gnole pattern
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
    if (mob:AnimationSub() == 0 and os.time() - transformTime > 300) then
        mob:AnimationSub(1);
        mob:setLocalVar("transformTime", os.time());
    elseif (mob:AnimationSub() == 1 and os.time() - transformTime > 300) then
        mob:AnimationSub(0);
        mob:setLocalVar("transformTime", os.time());
    end
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    local changeTime = mob:getLocalVar("changeTime");
    if (mob:AnimationSub() == 0 and mob:getBattleTime() - changeTime > 45) then
        mob:AnimationSub(1);
        mob:setLocalVar("changeTime", mob:getBattleTime());
    elseif (mob:AnimationSub() == 1 and mob:getBattleTime() - changeTime > 45) then
        mob:AnimationSub(0);
        mob:setLocalVar("changeTime", mob:getBattleTime());
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
