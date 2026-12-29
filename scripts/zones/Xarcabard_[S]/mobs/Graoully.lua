-----------------------------------
-- Area: Xarcabard [S]
--   NM: Graoully
-----------------------------------
-- LSB also sets sleep/silence immunities via addImmunity; Valhalla has no Lua addImmunity
-- binding (SQL pool immunities only). Silence-regain from red_dragon will not fire if the
-- pool is silence-immune — verify pool flags locally.
-----------------------------------

mixins = { require("scripts/mixins/families/red_dragon") }

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end
