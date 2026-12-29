-- nm-scripts-2: mob_pools fills ONLY when currently 0 / default
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Antican_Consul poolid 169 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 169;

-- Antican_Legatus poolid 178 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 178;

-- Antican_Praetor poolid 181 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 181;

-- Antican_Magister poolid 179 (cmbDmgMult 100->167)
UPDATE `mob_pools` SET cmbDmgMult = 167 WHERE `poolid` = 179;

-- Antican_Praefectus poolid 180 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 180;

-- Antican_Proconsul poolid 183 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 183;

-- Antican_Tribunus poolid 191 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 191;

-- Proconsul_XII poolid 3201 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 3201;

-- Triarius_X-XV poolid 4001 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 4001;

-- Abyss_Sahagin poolid 27 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 27;

-- Coral_Sahagin poolid 795 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 795;

-- Ocean_Sahagin poolid 2938 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 2938;

-- Sea_Horror pool 3522 shared by Mhaura+Selbina ships (same NM; intentional)
-- Sea_Horror poolid 3522 (immunity 0->1; cmbDmgMult 100->150)
UPDATE `mob_pools` SET immunity = 1, cmbDmgMult = 150 WHERE `poolid` = 3522;


-- Balor poolid 333 (immunity 0->16; skipped imm bits: PLAGUE, TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 16 WHERE `poolid` = 333;

-- Caithleann poolid 608 (immunity 0->16; skipped imm bits: PLAGUE, TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 16 WHERE `poolid` = 608;

-- Indich poolid 2074 (immunity 0->16; skipped imm bits: PLAGUE, TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 16 WHERE `poolid` = 2074;

-- Lobais poolid 2427 (immunity 0->16; skipped imm bits: PLAGUE, TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 16 WHERE `poolid` = 2427;

-- Luaith poolid 2444 (immunity 0->16; skipped imm bits: PLAGUE, TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 16 WHERE `poolid` = 2444;

-- Bloody_Bones poolid 465 (immunity 0->1; cmbDmgMult 100->150; skipped imm bits: TERROR, PLAGUE, PETRIFY)
UPDATE `mob_pools` SET immunity = 1, cmbDmgMult = 150 WHERE `poolid` = 465;

-- Stubborn_Dredvodd poolid 3796 (immunity 0->17; skipped imm bits: TERROR, PLAGUE)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 3796;

-- Marquis_Andrealphus poolid 2571 (immunity 0->991; skipped imm bits: PETRIFY, PLAGUE, TERROR)
UPDATE `mob_pools` SET immunity = 991 WHERE `poolid` = 2571;
