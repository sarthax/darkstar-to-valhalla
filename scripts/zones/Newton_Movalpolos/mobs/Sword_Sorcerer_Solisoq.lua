-----------------------------------
-- Area: Newton Movalpolos
--   NM: Sword Sorcerer Solisoq
-- Ported from LSB ee1f794
-- Skipped: xi.hunts
-- Chainspell mob ability id 692 (same as Sarameya / Botulus Rex)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setLocalVar("chainCount", 1);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    -- Uses Chainspell every 25%
    local chainCount = mob:getLocalVar("chainCount");
    local hpTrigger = { 75, 50, 25 };
    for k, v in pairs(hpTrigger) do
        if (mob:getHPP() <= v and chainCount == k and mob:hasStatusEffect(EFFECT_CHAINSPELL) == false) then
            mob:useMobAbility(692);
            mob:setLocalVar("chainCount", chainCount + 1);
        end
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
