-- nm-scripts-10: mob_pools fills ONLY when currently 0 / default
-- AND pool is not shared by differently-named mobs in other zones.
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Shatterskull_Mippdapp poolid 3588: SKIP SQL — shared across zones [85, 150] names=['ShatterskullMi', 'Shatterskull_Mippdapp']; apply resists in script only if needed
