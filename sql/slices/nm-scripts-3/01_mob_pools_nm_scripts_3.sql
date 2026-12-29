-- SHARED-POOL NOTE: some pools also appear on Nyzul_Isle (zone 77) under the same
-- mob name with spawntype SCRIPTED. Immunity/cmb fills still match those copies.
-- Do not UPDATE a pool used by a differently different mob in another zone.

-- nm-scripts-3: mob_pools fills ONLY when currently 0 / default
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Asphyxiated_Amsel poolid 267 (immunity 0->32)
UPDATE `mob_pools` SET immunity = 32 WHERE `poolid` = 267;

-- Burned_Bergmann poolid 585 (immunity 0->32)
UPDATE `mob_pools` SET immunity = 32 WHERE `poolid` = 585;

-- Crushed_Krause poolid 845 (immunity 0->32)
UPDATE `mob_pools` SET immunity = 32 WHERE `poolid` = 845;

-- Pulverized_Pfeffer poolid 3226 (immunity 0->32)
UPDATE `mob_pools` SET immunity = 32 WHERE `poolid` = 3226;

-- Smothered_Schmidt poolid 3680 (immunity 0->32)
UPDATE `mob_pools` SET immunity = 32 WHERE `poolid` = 3680;

-- Wounded_Wurfel poolid 4378 (immunity 0->32)
UPDATE `mob_pools` SET immunity = 32 WHERE `poolid` = 4378;

-- Flauros poolid 1362 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 1362;

-- Chandelier poolid 692 (cmbDmgMult 100->400)
UPDATE `mob_pools` SET cmbDmgMult = 400 WHERE `poolid` = 692;

-- Goblin_Wolfman poolid 1746 (cmbDmgMult 100->200)
UPDATE `mob_pools` SET cmbDmgMult = 200 WHERE `poolid` = 1746;

-- Dosetsu_Tree poolid 1093 (immunity 0->247; skipped imm bits: TERROR, PLAGUE)
UPDATE `mob_pools` SET immunity = 247 WHERE `poolid` = 1093;

-- Ereshkigal poolid 1252: KEEP immunity=32 (non-default; desired 32)

-- Lindwurm poolid 2420 (immunity 0->1; cmbDmgMult 100->150; skipped imm bits: TERROR)
UPDATE `mob_pools` SET immunity = 1, cmbDmgMult = 150 WHERE `poolid` = 2420;

-- Tyrannic_Tunnok poolid 4066 (immunity 0->257; cmbDmgMult 100->150)
UPDATE `mob_pools` SET immunity = 257, cmbDmgMult = 150 WHERE `poolid` = 4066;

-- Vouivre poolid 4258 (KEEP immunity=1 (non-default; desired 17); cmbDmgMult 100->150; skipped imm bits: TERROR, PETRIFY)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 4258;

-- Friar_Rush poolid 1425 (immunity 0->25; cmbDmgMult 100->150; skipped imm bits: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 25, cmbDmgMult = 150 WHERE `poolid` = 1425;

-- Ogama poolid 2948 (immunity 0->17; skipped imm bits: PETRIFY, TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 2948;

-- Sluagh poolid 5323 (immunity 0->55; cmbDmgMult 100->200; skipped imm bits: PETRIFY, TERROR, PLAGUE)
UPDATE `mob_pools` SET immunity = 55, cmbDmgMult = 200 WHERE `poolid` = 5323;

-- Crystal_Eater poolid 858 (cmbDmgMult 100->150; skipped imm bits: TERROR, PLAGUE, PETRIFY)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 858;
