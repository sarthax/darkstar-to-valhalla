-- nm-scripts-1: mob_pools immunity + cmbDmgMult for missing NM scripts
-- Sourced from LSB ee1f794 (addImmunity -> DSP IMMUNITY bits; BASE_DAMAGE_MULTIPLIER -> cmbDmgMult).
-- DSP has no Lua addImmunity; immunities are DB-only (status.lua / battleentity.h).
-- Bits: SLEEP=1 SILENCE=16 STUN=8. No bits for TERROR/PETRIFY/PLAGUE/separate dark|light sleep.

-- Denn_the_Orcavoiced poolid 999 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 999;

-- Fyuu_the_Seabellow poolid 1443 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 1443;

-- Qull_the_Shellbuster poolid 3291 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 3291;

-- Yarr_the_Pearleyed poolid 4467 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 4467;

-- Novv_the_Whitehearted poolid 2914 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 2914;

-- Mouu_the_Waverider poolid 2765 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 2765;

-- Voll_the_Sharkfinned poolid 4250 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 4250;

-- Worr_the_Clawfisted poolid 4377 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 4377;

-- Wuur_the_Sandcomber poolid 4383 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 4383;

-- Zuug_the_Shoreleaper poolid 4525 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 4525;

-- Epialtes poolid 1248 (skipped LSB imm: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 1248;

-- Hippolytos poolid 1961 (skipped LSB imm: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 1961;

-- Eurytos poolid 1262: SKIP — shared with Jugner Forest [S] (and many other
-- zone groups). Immunity applied only in Middle_Delkfutts_Tower/mobs/Eurytos.lua
-- via SLEEPRES/SILENCERES stand-in mods (no Lua addImmunity).

-- Ogygos poolid 2956 (skipped LSB imm: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 2956;

-- Polybotes poolid 3171 (skipped LSB imm: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 3171;

-- Rhoikos poolid 3359 (skipped LSB imm: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 3359;

-- Rhoitos poolid 3360 (skipped LSB imm: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 3360;

-- Centurio_X-I poolid 674 (skipped LSB imm: PETRIFY, TERROR)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 674;

-- Huu_Xalmo_the_Savage poolid 2016
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 2016;

-- Haty poolid 1899
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 1899;

-- Foreseer_Oramix poolid 1401 (skipped LSB imm: PLAGUE, TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 8, cmbDmgMult = 150 WHERE `poolid` = 1401;

-- Bonze_Marberry poolid 501 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17, cmbDmgMult = 150 WHERE `poolid` = 501;

-- Cwn_Cyrff poolid 876
UPDATE `mob_pools` SET immunity = 1 WHERE `poolid` = 876;

-- Oni_Carcass poolid 2982 (skipped LSB imm: TERROR)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 2982;

-- Ancient_Goobbue poolid 123 (skipped LSB imm: TERROR, PETRIFY)
UPDATE `mob_pools` SET immunity = 17 WHERE `poolid` = 123;

-- Haty (17220000): coords from sql/mob_spawn_points.sql — required for UpdateNMSpawnPoint
DELETE FROM `nm_spawn_points` WHERE `mobid` = 17220000;
INSERT INTO `nm_spawn_points` VALUES (17220000,0,-204.271,8.118,36.959);

-- Haty group 5981 (zone 108): was SPAWNTYPE_ATEVENING (2). Make SCRIPTED (128)
-- so engine evening auto-spawn stops; Zone.lua onGameHour pops it (night+full moon).
UPDATE `mob_groups` SET spawntype = 128 WHERE `groupid` = 5981 AND `zoneid` = 108 AND `poolid` = 1899;
