-- nm-scripts-8: mob_pools fills ONLY when currently 0 / default
-- AND pool is not shared by differently-named mobs in other zones.
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Pudding poolid 3218
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 3218;

-- Hawkeyed_Dnatbat poolid 1903: SKIP SQL — shared across zones [85, 149] names=['HawkeyedDnatba', 'Hawkeyed_Dnatbat']; apply resists in script only if needed

-- Swashstox_Beadblinker poolid 3824
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 3824;
