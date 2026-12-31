-- Wings of the Goddess hunt NMs: pools, groups, spawn points. No drops, no behaviour Lua.
-- Data from LandSandBoat sql/ dumps. Safe to re-run.

DELETE FROM `mob_skill_lists` WHERE skill_list_id IN (1190,1191,1192,1193);
INSERT INTO `mob_skill_lists` VALUES ('Big_Bang',1190,2218);
INSERT INTO `mob_skill_lists` VALUES ('Demoiselle_Desolee',1191,659);
INSERT INTO `mob_skill_lists` VALUES ('Olgoi-Khorkhoi',1192,426);
INSERT INTO `mob_skill_lists` VALUES ('Vasiliceratops',1193,2099);

DELETE FROM `mob_spell_lists` WHERE spell_list_id IN (400,401);
INSERT INTO `mob_spell_lists` VALUES ('Erle',400,156,1,255);
INSERT INTO `mob_spell_lists` VALUES ('Erle',400,185,1,255);
INSERT INTO `mob_spell_lists` VALUES ('Erle',400,208,1,255);
INSERT INTO `mob_spell_lists` VALUES ('Olgoi-Khorkhoi',401,160,1,255);
INSERT INTO `mob_spell_lists` VALUES ('Olgoi-Khorkhoi',401,189,1,255);

DELETE FROM `mob_pools` WHERE poolid IN (5846,6760,5876,5759,5760,5844,5870,5871,7073,6822,6733,5766,5772,6825,6858,5761,6857,7136,6885,6886);
INSERT INTO `mob_pools` VALUES (5846,'Boll_Weevil','Boll_Weevil',49,0x0000980100000000000000000000000000000000,1,1,8,240,100,0,1,0,1,2,0,0,244,129,0,0,0,0,0,49);
INSERT INTO `mob_pools` VALUES (6760,'Voirloup','Voirloup',132,0x0000F10700000000000000000000000000000000,2,2,1,360,100,0,1,0,1,2,15,0,0,131,5,0,0,0,0,132);
INSERT INTO `mob_pools` VALUES (5876,'Big_Bang','Big_Bang',82,0x0000C40800000000000000000000000000000000,1,1,11,240,100,0,1,0,0,2,6150,0,0,131,0,0,0,0,0,1190);
INSERT INTO `mob_pools` VALUES (5759,'Burlibix_Brawnback','Burlibix_Brawnback',133,0x0000FC0100000000000000000000000000000000,1,1,2,240,100,0,1,0,1,2,6150,32,0,155,0,0,0,0,0,981);
INSERT INTO `mob_pools` VALUES (5760,'Habergoass','Habergoass',55,0x0000BC0100000000000000000000000000000000,1,1,2,240,100,0,0,0,1,2,6150,0,0,129,0,0,0,0,0,55);
INSERT INTO `mob_pools` VALUES (5844,'Ankabut','Ankabut',235,0x0000360100000000000000000000000000000000,1,1,7,240,100,0,0,0,1,2,0,0,1,1153,0,0,0,0,0,235);
INSERT INTO `mob_pools` VALUES (5870,'Olgoi-Khorkhoi','Olgoi-Khorkhoi',258,0x0000A80100000000000000000000000000000000,4,5,7,240,100,0,0,0,1,2,23,32,0,1177,0,0,401,0,64,1192);
INSERT INTO `mob_pools` VALUES (5871,'Peaseblossom','Peaseblossom',195,0x0000EE0700000000000000000000000000000000,4,5,7,240,100,0,0,0,0,2,6166,32,0,537,8,0,2,0,0,195);
INSERT INTO `mob_pools` VALUES (7073,'Vasiliceratops','Vasiliceratops',257,0x0000B90800000000000000000000000000000000,1,1,5,240,100,1024,0,0,0,2,7,0,7,131,0,0,0,0,0,1193);
INSERT INTO `mob_pools` VALUES (6822,'Erle','Erle',48,0x0000100100000000000000000000000000000000,1,4,2,240,100,0,0,0,1,2,6166,32,0,1689,8,0,400,0,0,0);
INSERT INTO `mob_pools` VALUES (6733,'Tiffenotte','Tiffenotte',195,0x0000EE0700000000000000000000000000000000,3,3,0,240,100,0,0,0,0,2,6150,0,0,513,8,0,1,0,0,195);
INSERT INTO `mob_pools` VALUES (5766,'Demoiselle_Desolee','Demoiselle_Desolee',113,0x0000C00100000000000000000000000000000000,1,1,8,240,100,0,0,0,1,2,6150,32,0,643,0,0,0,0,0,1191);
INSERT INTO `mob_pools` VALUES (5772,'Centipedal_Centruroides','Centipedal_Centruroides',217,0x0000C30800000000000000000000000000000000,1,1,7,240,100,0,1,0,1,2,6150,0,0,0,0,0,0,0,0,217);
INSERT INTO `mob_pools` VALUES (6825,'Hemodrosophila','Hemodrosophila',131,0x0000DC0700000000000000000000000000000000,4,4,3,240,100,0,1,0,0,2,0,0,0,1667,8,0,2,0,0,131);
INSERT INTO `mob_pools` VALUES (6858,'Came-cruse','Came-cruse',91,0x0000310700000000000000000000000000000000,4,1,11,240,100,0,1,0,0,2,6150,0,0,643,16,0,2,0,0,0);
INSERT INTO `mob_pools` VALUES (5761,'GrandGoule','GrandGoule',118,0x0000B10800000000000000000000000000000000,1,1,3,240,100,0,1,0,0,2,6150,0,0,0,0,0,0,0,0,118);
INSERT INTO `mob_pools` VALUES (6857,'Scylla','Scylla',211,0x0000AF0800000000000000000000000000000000,5,1,6,240,100,0,1,1,1,2,6150,32,0,663,12,0,0,0,0,211);
INSERT INTO `mob_pools` VALUES (7136,'Prince_Orobas','Prince_Orobas',169,0x0000AC0800000000000000000000000000000000,1,1,4,240,100,0,1,1,1,2,0,32,0,139,0,0,0,0,0,169);
INSERT INTO `mob_pools` VALUES (6885,'Ethniu','Ethniu',115,0x01001D0702110221023102410251CB61CB710000,16,4,11,240,100,0,1,1,1,2,6150,32,0,1565,8,0,2,0,0,115);
INSERT INTO `mob_pools` VALUES (6886,'Tethra','Tethra',115,0x01001D0505110521053105410551CE6100700000,4,16,11,240,100,0,1,1,1,2,6150,32,0,541,8,0,2,0,0,115);

DELETE FROM `mob_groups` WHERE groupid IN (32100,32101,32102,32103,32104,32105,32106,32107,32108,32109,32110,32111,32112,32113,32114,32115,32116,32117,32118,32119,32120,32121);
INSERT INTO `mob_groups` VALUES (32100,5846,82,5400,0,0,0,0,56,57,0);
INSERT INTO `mob_groups` VALUES (32101,6760,82,0,32,0,0,0,89,89,0);
INSERT INTO `mob_groups` VALUES (32102,4264,82,0,128,0,0,0,74,78,0);
INSERT INTO `mob_groups` VALUES (32103,5876,83,0,32,0,0,0,75,75,0);
INSERT INTO `mob_groups` VALUES (32104,5759,84,0,32,0,0,0,75,75,0);
INSERT INTO `mob_groups` VALUES (32105,5760,84,0,32,0,8000,0,64,64,0);
INSERT INTO `mob_groups` VALUES (32106,5844,88,0,32,0,0,0,50,53,0);
INSERT INTO `mob_groups` VALUES (32107,5870,88,5400,0,0,4500,5000,53,54,0);
INSERT INTO `mob_groups` VALUES (32108,5871,88,0,128,0,0,0,74,74,0);
INSERT INTO `mob_groups` VALUES (32109,7073,89,0,32,0,18750,0,88,89,0);
INSERT INTO `mob_groups` VALUES (32110,1151,91,0,32,0,7700,0,65,68,0);
INSERT INTO `mob_groups` VALUES (32111,6822,91,0,32,0,6200,0,62,62,0);
INSERT INTO `mob_groups` VALUES (32112,6733,95,7200,0,0,0,0,72,72,0);
INSERT INTO `mob_groups` VALUES (32113,5766,96,0,32,0,20000,0,83,84,0);
INSERT INTO `mob_groups` VALUES (32114,5772,97,0,32,0,9500,0,81,83,0);
INSERT INTO `mob_groups` VALUES (32115,6825,97,0,32,0,0,0,79,82,0); -- level is an ESTIMATE
INSERT INTO `mob_groups` VALUES (32116,6858,136,0,128,0,10000,0,82,82,0);
INSERT INTO `mob_groups` VALUES (32117,5761,136,0,32,0,10000,0,83,83,0);
INSERT INTO `mob_groups` VALUES (32118,6857,136,0,128,0,0,0,85,85,0);
INSERT INTO `mob_groups` VALUES (32119,7136,137,0,128,0,0,0,87,87,0);
INSERT INTO `mob_groups` VALUES (32120,6885,175,0,128,0,0,0,80,80,0);
INSERT INTO `mob_groups` VALUES (32121,6886,175,0,128,0,0,0,80,80,0);

DELETE FROM `mob_spawn_points` WHERE mobid IN (17113332,17113175,17113463,17117349,17121399,17121603,17137705,17137859,17137976,17141885,17150047,17150081,17166669,17170569,17174709,17174682,17334523,17334482,17334336,17338462,17494093,17494213);
INSERT INTO `mob_spawn_points` VALUES (17113332,'Boll_Weevil','Boll Weevil',32100,444.051,-0.373,-154.413,138);
INSERT INTO `mob_spawn_points` VALUES (17113175,'Voirloup','Voirloup',32101,-197.795,-0.346,-119.842,224);
INSERT INTO `mob_spawn_points` VALUES (17113463,'Vulkodlac','Vulkodlac',32102,10.949,-12.659,-510.149,99);
INSERT INTO `mob_spawn_points` VALUES (17117349,'Big_Bang','Big Bang',32103,-442.500,-48.000,-314.300,60);
INSERT INTO `mob_spawn_points` VALUES (17121399,'Burlibix_Brawnback','Burlibix Brawnback',32104,-152.000,-9.200,464.000,60);
INSERT INTO `mob_spawn_points` VALUES (17121603,'Habergoass','Habergoass',32105,137.000,8.500,-472.000,60);
INSERT INTO `mob_spawn_points` VALUES (17137705,'Ankabut','Ankabut',32106,678.599,-10.219,532.811,9);
INSERT INTO `mob_spawn_points` VALUES (17137859,'Olgoi-Khorkhoi','Olgoi-Khorkhoi',32107,284.162,-20.243,1055.865,5);
INSERT INTO `mob_spawn_points` VALUES (17137976,'Peaseblossom','Peaseblossom',32108,-420.585,44.885,32.210,94);
INSERT INTO `mob_spawn_points` VALUES (17141885,'Vasiliceratops','Vasiliceratops',32109,310.285,31.511,-481.958,17);
INSERT INTO `mob_spawn_points` VALUES (17150047,'Dyinyinga','Dyinyinga',32110,176.06,-31.94,-204.13,240);
INSERT INTO `mob_spawn_points` VALUES (17150081,'Erle','Erle',32111,-298.487,3.637,54.586,242);
INSERT INTO `mob_spawn_points` VALUES (17166669,'Tiffenotte','Tiffenotte',32112,-222.439,-25.552,535.278,102);
INSERT INTO `mob_spawn_points` VALUES (17170569,'Demoiselle_Desolee','Demoiselle Desolee',32113,-51.734,-28.457,686.549,127);
INSERT INTO `mob_spawn_points` VALUES (17174709,'Centipedal_Centruroides','Centipedal Centruroides',32114,133.834,22.199,-208.700,239);
INSERT INTO `mob_spawn_points` VALUES (17174682,'Hemodrosophila','Hemodrosophila',32115,-247.246,-8.446,136.097,148);
INSERT INTO `mob_spawn_points` VALUES (17334523,'Came-cruse','Came-cruse',32116,-48.514,-100.279,-0.269,15);
INSERT INTO `mob_spawn_points` VALUES (17334482,'Grand_Goule','Grand\'Goule',32117,-242.000,-80.300,-127.000,60);
INSERT INTO `mob_spawn_points` VALUES (17334336,'Scylla','Scylla',32118,281.795,-0.397,233.704,229);
INSERT INTO `mob_spawn_points` VALUES (17338462,'Prince_Orobas','Prince Orobas',32119,15.392,-23.847,-159.152,13);
INSERT INTO `mob_spawn_points` VALUES (17494093,'Ethniu','Ethniu',32120,153.554,-15.375,286.063,221);
INSERT INTO `mob_spawn_points` VALUES (17494213,'Tethra','Tethra',32121,113.621,8.584,-81.806,54);

-- Existing rows that only lacked a position
UPDATE `mob_spawn_points` SET pos_x=366.790, pos_y=-31.435, pos_z=419.763, pos_rot=68 WHERE mobid=17117250; -- Pallas
UPDATE `mob_spawn_points` SET pos_x=609.115, pos_y=-25.537, pos_z=652.147, pos_rot=127 WHERE mobid=17174561; -- Muq_Shabeel
UPDATE `mob_spawn_points` SET pos_x=51.000, pos_y=32.000, pos_z=279.000, pos_rot=127 WHERE mobid=17178689; -- Coquecigrue

-- Olgoi-Khorkhoi alternate spawn points (used once a script calls UpdateNMSpawnPoint)
DELETE FROM `nm_spawn_points` WHERE mobid = 17137859;
INSERT INTO `nm_spawn_points` VALUES (17137859,0,318.836,-30.032,1059.678);
INSERT INTO `nm_spawn_points` VALUES (17137859,1,325.058,-30.335,1070.703);
INSERT INTO `nm_spawn_points` VALUES (17137859,2,306.609,-27.978,1076.948);
INSERT INTO `nm_spawn_points` VALUES (17137859,3,309.911,-28.852,1073.993);
INSERT INTO `nm_spawn_points` VALUES (17137859,4,313.410,-30.970,1058.780);
INSERT INTO `nm_spawn_points` VALUES (17137859,5,321.457,-30.000,1078.293);

-- lottery NMs that were on a plain timer: spawn only through their placeholder
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 3083 AND zoneid = 81; -- Skogs_Fru (was 0/3960)
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 10988 AND zoneid = 82; -- Drumskull (was 0/10000)
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 3473 AND zoneid = 84; -- LaVelue (was 0/86400)
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 3925 AND zoneid = 88; -- Gloomanita (was 0/7200)
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 13723 AND zoneid = 89; -- Kotan-kor_Kamuy (was 0/7200)
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 4142 AND zoneid = 89; -- Scitalis (was 0/3960)
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 4850 AND zoneid = 95; -- Jeduah (was 0/3960)
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 5006 AND zoneid = 96; -- Kirtimukha (was 0/14400)
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 5242 AND zoneid = 98; -- Balam-Quitz (was 0/3960)
UPDATE `mob_groups` SET spawntype = 32, respawntime = 0 WHERE groupid = 7449 AND zoneid = 137; -- Graoully (was 0/0)

-- Becut: Gigas lottery NM. Level, HP, drop rates, damage and skill animation are estimates.
DELETE FROM `mob_skills` WHERE mob_skill_id = 2367;
INSERT INTO `mob_skills` VALUES (2367,2111,'moribund_hack',1,10.0,2000,1500,4,0,0,0,0,0,0);
DELETE FROM `mob_skill_lists` WHERE skill_list_id = 1194;
INSERT INTO `mob_skill_lists` VALUES ('Becut',1194,662);
INSERT INTO `mob_skill_lists` VALUES ('Becut',1194,663);
INSERT INTO `mob_skill_lists` VALUES ('Becut',1194,664);
INSERT INTO `mob_skill_lists` VALUES ('Becut',1194,665);
INSERT INTO `mob_skill_lists` VALUES ('Becut',1194,666);
INSERT INTO `mob_skill_lists` VALUES ('Becut',1194,667);
INSERT INTO `mob_skill_lists` VALUES ('Becut',1194,2367);
DELETE FROM `mob_droplist` WHERE dropid = 4606;
INSERT INTO `mob_droplist` VALUES (4606,0,0,1000,2811,150);
INSERT INTO `mob_droplist` VALUES (4606,0,0,1000,2815,150);
DELETE FROM `mob_pools` WHERE poolid = 7204;
INSERT INTO `mob_pools` VALUES (7204,'Becut','Becut',126,0x0000120100000000000000000000000000000000,1,1,11,240,150,0,1,0,1,2,0,0,449,131,0,0,0,1,0,1194);
DELETE FROM `mob_groups` WHERE groupid = 32122;
INSERT INTO `mob_groups` VALUES (32122,7204,136,0,32,4606,10000,0,83,83,0);
DELETE FROM `mob_spawn_points` WHERE mobid = 17334356;
INSERT INTO `mob_spawn_points` VALUES (17334356,'Becut','Becut',32122,-118.000,-19.800,-338.000,0);
