-- nm-scripts-4: mob_pools fills ONLY when currently 0 / default
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Aa_Xalmo_the_Savage poolid 17 (immunity 0->7)
UPDATE `mob_pools` SET immunity = 7 WHERE `poolid` = 17;

-- Almighty_Apkallu poolid 94 (immunity 0->35; skipped imm bits: TERROR, PETRIFY, PLAGUE)
UPDATE `mob_pools` SET immunity = 35 WHERE `poolid` = 94;

-- Proteus poolid 3207 (immunity 0->17; skipped imm bits: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 3207;

-- Likho poolid 2414 (immunity 0->23; skipped imm bits: TERROR)
UPDATE `mob_pools` SET immunity = 23 WHERE `poolid` = 2414;
