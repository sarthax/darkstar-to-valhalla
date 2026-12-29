-- nm-scripts-5: mob_pools fills ONLY when currently 0 / default
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Bullheaded_Grosvez poolid 576 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 576;

-- Altedour_I_Tavnazia poolid 99 (immunity 0->24; cmbDmgMult 100->250)
UPDATE `mob_pools` SET immunity = 24, cmbDmgMult = 250 WHERE `poolid` = 99;

-- Lamina poolid 2369 (immunity 0->7; skipped imm bits: PETRIFY)
UPDATE `mob_pools` SET immunity = 7 WHERE `poolid` = 2369;

-- Wandering_Ghost poolid 4284 (immunity 0->17)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 4284;

-- Bomb_Bastard poolid 494: KEEP immunity=8 (non-default; desired 25); skipped imm bits: TERROR, PETRIFY

-- Bomb_Prince poolid 496: KEEP immunity=8 (non-default; desired 25); skipped imm bits: TERROR, PETRIFY

-- Bomb_Princess poolid 497: KEEP immunity=8 (non-default; desired 25); skipped imm bits: TERROR, PETRIFY

-- Salamander poolid 3444 (immunity 0->17; skipped imm bits: PETRIFY, TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 3444;

-- Forger poolid 1407 (immunity 0->25; cmbDmgMult 100->175; skipped imm bits: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 25, cmbDmgMult = 175 WHERE `poolid` = 1407;

-- Kettenkaefer poolid 2214 (immunity 0->1; cmbDmgMult 100->150)
UPDATE `mob_pools` SET immunity = 1, cmbDmgMult = 150 WHERE `poolid` = 2214;

-- Baumesel poolid 375 (immunity 0->1; skipped imm bits: PETRIFY, PLAGUE)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 375;

-- Zizzy_Zillah poolid 4509 (immunity 0->1; cmbDmgMult 100->200; skipped imm bits: TERROR, PLAGUE)
UPDATE `mob_pools` SET immunity = 1, cmbDmgMult = 200 WHERE `poolid` = 4509;

-- Bloodlapper poolid 459: KEEP immunity=16 (non-default; desired 16)

-- Goblin_Collector poolid 1645 (immunity 0->119; cmbDmgMult 100->450; skipped imm bits: TERROR, PLAGUE)
UPDATE `mob_pools` SET immunity = 119, cmbDmgMult = 450 WHERE `poolid` = 1645;

-- Sugaar poolid 4680 (immunity 0->87; skipped imm bits: PETRIFY)
UPDATE `mob_pools` SET immunity = 87 WHERE `poolid` = 4680;

-- Tres_Duendes poolid 3997: skipped imm bits: PETRIFY

-- Nussknacker poolid 2923 (immunity 0->17; cmbDmgMult 100->150)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 2923;

-- Nightmare_Vase poolid 2873 (immunity 0->1; skipped imm bits: TERROR)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 2873;

-- Masan poolid 2584 (cmbDmgMult 100->150; skipped imm bits: TERROR)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 2584;

-- Pahh_the_Gullcaller poolid 3084 (immunity 0->17; cmbDmgMult 100->150; skipped imm bits: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 3084;

-- Seww_the_Squidlimbed poolid 3558 (immunity 0->17; cmbDmgMult 100->150; skipped imm bits: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 3558;

-- Giollemitte_B_Feroun poolid 1605 (immunity 0->24)
UPDATE `mob_pools` SET immunity = 24 WHERE `poolid` = 1605;

-- Bendigeit_Vran group 5968 (zone 108): was SPAWNTYPE_ATEVENING (2) → SCRIPTED (128)
UPDATE `mob_groups` SET spawntype = 128 WHERE `groupid` = 5968 AND `zoneid` = 108 AND `poolid` = 390;

-- SHARED-POOL NOTE: Zizzy_Zillah / Nightmare_Vase pools also appear on Nyzul (zone 77)
-- under the same names (scripted). Fills still match those copies.
