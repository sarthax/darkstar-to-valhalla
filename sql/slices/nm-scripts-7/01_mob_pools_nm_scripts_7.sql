-- nm-scripts-7: mob_pools fills ONLY when currently 0 / default
-- AND pool is not shared by differently-named mobs in other zones.
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Ixtab poolid 2111
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 2111;

-- Enkelados poolid 1233 (skipped imm bits: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 1233;

-- Steam_Cleaner poolid 3763 (skipped imm bits: TERROR, PLAGUE)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 3763;

-- Graoully poolid 1790
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 1790;

-- Mischievous_Micholas poolid 2677 (shared zones [77, 123] same name — intentional) (skipped imm bits: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 2677;

-- Odontotyrannus poolid 2944 (shared zones [99, 151] same name — intentional)
UPDATE `mob_pools` SET cmbDmgMult = 250 WHERE `poolid` = 2944;
