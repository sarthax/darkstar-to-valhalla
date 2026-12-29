-- SHARED-POOL NOTE: Aquarius/Unut/Ellyllon pools also on Nyzul (zone 77) same names.
-- nm-scripts-6: mob_pools fills ONLY when currently 0 / default
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Death_from_Above poolid 939 (immunity 0->17; skipped imm bits: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 939;

-- Sacrificial_Goblet poolid 3434 (immunity 0->1; cmbDmgMult 100->150; skipped imm bits: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 1, cmbDmgMult = 150 WHERE `poolid` = 3434;

-- Aquarius poolid 206 (immunity 0->257; cmbDmgMult 100->150)
UPDATE `mob_pools` SET immunity = 257, cmbDmgMult = 150 WHERE `poolid` = 206;

-- Unut poolid 4103 (immunity 0->1; cmbDmgMult 100->150)
UPDATE `mob_pools` SET immunity = 1, cmbDmgMult = 150 WHERE `poolid` = 4103;

-- Dog_Guardian poolid 1075 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 1075;

-- Owl_Guardian poolid 3081 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 3081;

-- Skull_of_Envy poolid 3654 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 3654;

-- Skull_of_Gluttony poolid 3655 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 3655;

-- Skull_of_Greed poolid 3656 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 3656;

-- Skull_of_Lust poolid 3657 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 3657;

-- Skull_of_Pride poolid 3658 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 3658;

-- Skull_of_Sloth poolid 3659 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 3659;

-- Skull_of_Wrath poolid 3660 (immunity 0->1)
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 3660;

-- Sarcopsylla poolid 4883 (immunity 0->23; skipped imm bits: PETRIFY)
UPDATE `mob_pools` SET immunity = 23 WHERE `poolid` = 4883;

-- Scitalis poolid 3501 (immunity 0->147; skipped imm bits: PETRIFY)
UPDATE `mob_pools` SET immunity = 147 WHERE `poolid` = 3501;

-- Ellyllon poolid 1201 (cmbDmgMult 100->150)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 1201;

-- Eurymedon poolid 1261 (immunity 0->17; skipped imm bits: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 1261;

-- Ophion poolid 2988 (immunity 0->17; skipped imm bits: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 2988;

-- Elusive_Edwin poolid 1203 (immunity 0->7)
UPDATE `mob_pools` SET immunity = 7 WHERE `poolid` = 1203;

-- Hinge_Oil poolid 1958 (immunity 0->17; cmbDmgMult 100->150; skipped imm bits: TERROR)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 1958;
