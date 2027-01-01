-- WotG [S] lottery NMs that had a placeholder in LandSandBoat but spawned at server start.
-- Needs scripts/globals/wotg_lottery.lua. Import after wotg_zone_sweep_spawnfix.sql.
-- 32 = SPAWNTYPE_LOTTERY

UPDATE `mob_groups` SET spawntype = 32 WHERE groupid = 4530 AND zoneid = 92 AND spawntype = 0; -- Ea_Tho_Cruelheart
UPDATE `mob_groups` SET spawntype = 32 WHERE groupid = 4499 AND zoneid = 92 AND spawntype = 0; -- Ba_Tho_Mercifulheart
UPDATE `mob_groups` SET spawntype = 32 WHERE groupid = 5536 AND zoneid = 99 AND spawntype = 0; -- Zhuu_Buxu_the_Silent
UPDATE `mob_groups` SET spawntype = 32 WHERE groupid = 5381 AND zoneid = 99 AND spawntype = 0; -- Aa_Xalmo_the_Savage
UPDATE `mob_groups` SET spawntype = 32 WHERE groupid = 10911 AND zoneid = 85 AND spawntype = 0; -- HawkeyedDnatba
UPDATE `mob_groups` SET spawntype = 32 WHERE groupid = 10916 AND zoneid = 85 AND spawntype = 0; -- AshmakerGotblu

-- Zhuu_Buxu_the_Silent had level 0
UPDATE `mob_groups` SET minLevel = 80, maxLevel = 84 WHERE groupid = 5536 AND zoneid = 99 AND minLevel = 0;
