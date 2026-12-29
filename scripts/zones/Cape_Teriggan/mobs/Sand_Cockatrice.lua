-----------------------------------
-- Area: Cape Teriggan
--  MOB: Sand Cockatrice
-----------------------------------

mixins = { require("scripts/mixins/families/cockatrice") }


require("scripts/globals/fieldsofvalor");

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    checkRegime(player,mob,107,2);
    checkRegime(player,mob,108,1);
end;
