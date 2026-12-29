-----------------------------------
-- Area: Yhoator Jungle
--  MOB: Noctonberry Ninja
-----------------------------------

mixins = { require("scripts/mixins/families/tonberry") }


require("scripts/globals/fieldsofvalor");

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    checkRegime(player,mob,133,1);
end;
