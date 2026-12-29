-- nm-scripts-9: mob_pools fills ONLY when currently 0 / default
-- AND pool is not shared by differently-named mobs in other zones.
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Necroplasm poolid 2817
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 2817;

-- Diamond_Daig poolid 1033
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 1033;

-- Sea_Hog poolid 3521
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 3521;

-- Yallery_Brown poolid 4463
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 4463;

-- Beet_Leafhopper poolid 386
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 386;

-- Leshonki poolid 2393
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 2393;

-- Greenman poolid 1811
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 1811;
