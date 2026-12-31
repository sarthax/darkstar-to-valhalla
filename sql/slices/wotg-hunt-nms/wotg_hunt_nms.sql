-- Wings of the Goddess hunt NMs: pools, groups, spawn points. Pools, spawns, drops and behaviour data.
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
INSERT INTO `mob_pools` VALUES (5876,'Big_Bang','Big_Bang',82,0x0000C40800000000000000000000000000000000,1,1,11,240,100,0,1,0,0,2,7,0,0,131,0,0,0,0,0,1190);
INSERT INTO `mob_pools` VALUES (5759,'Burlibix_Brawnback','Burlibix_Brawnback',133,0x0000FC0100000000000000000000000000000000,1,1,2,240,100,0,1,0,1,2,7,32,0,155,0,0,0,0,0,981);
INSERT INTO `mob_pools` VALUES (5760,'Habergoass','Habergoass',55,0x0000BC0100000000000000000000000000000000,1,1,2,240,100,0,0,0,1,2,7,0,0,129,0,0,0,0,0,55);
INSERT INTO `mob_pools` VALUES (5844,'Ankabut','Ankabut',235,0x0000360100000000000000000000000000000000,1,1,7,240,100,0,0,0,1,2,0,0,1,1153,0,0,0,0,0,235);
INSERT INTO `mob_pools` VALUES (5870,'Olgoi-Khorkhoi','Olgoi-Khorkhoi',258,0x0000A80100000000000000000000000000000000,4,5,7,240,100,0,0,0,1,2,23,32,0,1177,0,0,401,0,64,1192);
INSERT INTO `mob_pools` VALUES (5871,'Peaseblossom','Peaseblossom',195,0x0000EE0700000000000000000000000000000000,4,5,7,240,100,0,0,0,0,2,23,32,0,537,8,0,2,0,0,195);
INSERT INTO `mob_pools` VALUES (7073,'Vasiliceratops','Vasiliceratops',257,0x0000B90800000000000000000000000000000000,1,1,5,240,100,1024,0,0,0,2,7,0,7,131,0,0,0,0,0,1193);
INSERT INTO `mob_pools` VALUES (6822,'Erle','Erle',48,0x0000100100000000000000000000000000000000,1,4,2,240,100,0,0,0,1,2,23,32,0,1689,8,0,400,0,0,0);
INSERT INTO `mob_pools` VALUES (6733,'Tiffenotte','Tiffenotte',195,0x0000EE0700000000000000000000000000000000,3,3,0,240,100,0,0,0,0,2,7,0,0,513,8,0,1,0,0,195);
INSERT INTO `mob_pools` VALUES (5766,'Demoiselle_Desolee','Demoiselle_Desolee',113,0x0000C00100000000000000000000000000000000,1,1,8,240,100,0,0,0,1,2,7,32,0,643,0,0,0,0,0,1191);
INSERT INTO `mob_pools` VALUES (5772,'Centipedal_Centruroides','Centipedal_Centruroides',217,0x0000C30800000000000000000000000000000000,1,1,7,240,100,0,1,0,1,2,7,0,0,0,0,0,0,0,0,217);
INSERT INTO `mob_pools` VALUES (6825,'Hemodrosophila','Hemodrosophila',131,0x0000DC0700000000000000000000000000000000,4,4,3,240,100,0,1,0,0,2,0,0,0,1667,8,0,2,0,0,131);
INSERT INTO `mob_pools` VALUES (6858,'Came-cruse','Came-cruse',91,0x0000310700000000000000000000000000000000,4,1,11,240,100,0,1,0,0,2,7,0,0,643,16,0,2,0,0,0);
INSERT INTO `mob_pools` VALUES (5761,'GrandGoule','GrandGoule',118,0x0000B10800000000000000000000000000000000,1,1,3,240,100,0,1,0,0,2,7,0,0,0,0,0,0,0,0,118);
INSERT INTO `mob_pools` VALUES (6857,'Scylla','Scylla',211,0x0000AF0800000000000000000000000000000000,5,1,6,240,100,0,1,1,1,2,7,32,0,663,12,0,0,0,0,211);
INSERT INTO `mob_pools` VALUES (7136,'Prince_Orobas','Prince_Orobas',169,0x0000AC0800000000000000000000000000000000,1,1,4,240,100,0,1,1,1,2,0,32,0,139,0,0,0,0,0,169);
INSERT INTO `mob_pools` VALUES (6885,'Ethniu','Ethniu',115,0x01001D0702110221023102410251CB61CB710000,16,4,11,240,100,0,1,1,1,2,7,32,0,1565,8,0,2,0,0,115);
INSERT INTO `mob_pools` VALUES (6886,'Tethra','Tethra',115,0x01001D0505110521053105410551CE6100700000,4,16,11,240,100,0,1,1,1,2,7,32,0,541,8,0,2,0,0,115);

DELETE FROM `mob_groups` WHERE groupid IN (32100,32101,32102,32103,32104,32105,32106,32107,32108,32109,32110,32111,32112,32113,32114,32115,32116,32117,32118,32119,32120,32121);
INSERT INTO `mob_groups` VALUES (32100,5846,82,5400,0,4608,0,0,56,57,0);
INSERT INTO `mob_groups` VALUES (32101,6760,82,0,32,4610,0,0,89,89,0);
INSERT INTO `mob_groups` VALUES (32102,4264,82,0,128,4611,0,0,74,78,0);
INSERT INTO `mob_groups` VALUES (32103,5876,83,0,32,4612,0,0,75,75,0);
INSERT INTO `mob_groups` VALUES (32104,5759,84,0,32,4615,0,0,75,75,0);
INSERT INTO `mob_groups` VALUES (32105,5760,84,0,32,4616,8000,0,64,64,0);
INSERT INTO `mob_groups` VALUES (32106,5844,88,0,32,4617,0,0,50,53,0);
INSERT INTO `mob_groups` VALUES (32107,5870,88,5400,0,4618,4500,5000,53,54,0);
INSERT INTO `mob_groups` VALUES (32108,5871,88,0,128,4619,0,0,74,74,0);
INSERT INTO `mob_groups` VALUES (32109,7073,89,0,32,4621,18750,0,88,89,0);
INSERT INTO `mob_groups` VALUES (32110,1151,91,0,32,4625,7700,0,65,68,0);
INSERT INTO `mob_groups` VALUES (32111,6822,91,0,32,4626,6200,0,62,62,0);
INSERT INTO `mob_groups` VALUES (32112,6733,95,7200,0,4627,0,0,72,72,0);
INSERT INTO `mob_groups` VALUES (32113,5766,96,0,32,4628,20000,0,83,84,0);
INSERT INTO `mob_groups` VALUES (32114,5772,97,0,32,4631,9500,0,81,83,0);
INSERT INTO `mob_groups` VALUES (32115,6825,97,0,32,4632,0,0,79,82,0); -- level is an ESTIMATE
INSERT INTO `mob_groups` VALUES (32116,6858,136,0,128,4635,10000,0,82,82,0);
INSERT INTO `mob_groups` VALUES (32117,5761,136,0,32,4647,10000,0,83,83,0);
INSERT INTO `mob_groups` VALUES (32118,6857,136,0,128,4636,0,0,85,85,0);
INSERT INTO `mob_groups` VALUES (32119,7136,137,0,128,4637,0,0,87,87,0);
INSERT INTO `mob_groups` VALUES (32120,6885,175,0,128,4644,0,0,80,80,0);
INSERT INTO `mob_groups` VALUES (32121,6886,175,0,128,4646,0,0,80,80,0);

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

-- Loot (dropid 4607-4647). Rates: FFXIDB TH0 where 30+ kills, otherwise LandSandBoat.
DELETE FROM `mob_droplist` WHERE dropid IN (4607,4608,4609,4610,4611,4612,4613,4614,4615,4616,4617,4618,4619,4620,4621,4622,4623,4624,4625,4626,4627,4628,4629,4630,4631,4632,4633,4634,4635,4636,4637,4638,4639,4640,4641,4642,4643,4644,4645,4646,4647);
INSERT INTO `mob_droplist` VALUES (4607,0,0,1000,16036,120); -- Goblintrap: wilhelms_earring
INSERT INTO `mob_droplist` VALUES (4608,0,0,1000,15852,159); -- Boll_Weevil: nasatyas_ring
INSERT INTO `mob_droplist` VALUES (4609,0,0,1000,2822,100); -- Drumskull_Zogdregg: aptant_of_secan
INSERT INTO `mob_droplist` VALUES (4609,0,0,1000,2820,100); -- Drumskull_Zogdregg: aptant_of_geoc
INSERT INTO `mob_droplist` VALUES (4610,0,0,1000,18771,91); -- Voirloup: lyft_sainti
INSERT INTO `mob_droplist` VALUES (4611,0,0,1000,2521,240); -- Vulkodlac: gnole_claw
INSERT INTO `mob_droplist` VALUES (4611,0,0,1000,15915,150); -- Vulkodlac: sothic_rope
INSERT INTO `mob_droplist` VALUES (4612,0,0,1000,2814,100); -- Big_Bang: aptant_of_bellum
INSERT INTO `mob_droplist` VALUES (4613,0,0,1000,19124,198); -- Judgmental_Julika: creve-coeur
INSERT INTO `mob_droplist` VALUES (4614,0,0,1000,2812,130); -- Warabouc: aptant_of_aecus
INSERT INTO `mob_droplist` VALUES (4614,0,0,1000,2820,179); -- Warabouc: aptant_of_geoc
INSERT INTO `mob_droplist` VALUES (4615,0,0,1000,15854,100); -- Burlibix_Brawnback: sortie_ring
INSERT INTO `mob_droplist` VALUES (4616,0,0,1000,11405,100); -- Habergoass: kyoshu_kyahan
INSERT INTO `mob_droplist` VALUES (4617,0,0,1000,19277,120); -- Ankabut: tsugumi
INSERT INTO `mob_droplist` VALUES (4618,0,0,1000,18768,124); -- Olgoi-Khorkhoi: poppet_katars
INSERT INTO `mob_droplist` VALUES (4619,0,0,1000,2808,164); -- Peaseblossom: vial_of_ebon_pigment
INSERT INTO `mob_droplist` VALUES (4619,0,0,1000,2809,130); -- Peaseblossom: vial_of_furia_pigment
INSERT INTO `mob_droplist` VALUES (4620,0,0,1000,11408,70); -- Sarcopsylla: moranas_pigaches
INSERT INTO `mob_droplist` VALUES (4621,0,0,1000,18508,100); -- Vasiliceratops: lyft_voulge
INSERT INTO `mob_droplist` VALUES (4622,0,0,1000,2821,153); -- Croque-Mitaine: aptant_of_haelan
INSERT INTO `mob_droplist` VALUES (4622,0,0,1000,2816,119); -- Croque-Mitaine: aptant_of_tachus
INSERT INTO `mob_droplist` VALUES (4623,0,0,1000,19306,100); -- Nommo: lyft_lance
INSERT INTO `mob_droplist` VALUES (4624,0,0,1000,11406,100); -- Delicieuse_Delphine: stimulus_sabots
INSERT INTO `mob_droplist` VALUES (4625,0,0,1000,15759,273); -- Dyinyinga: mahant_sandals
INSERT INTO `mob_droplist` VALUES (4625,0,0,1000,2509,23); -- Dyinyinga: slug_eye
INSERT INTO `mob_droplist` VALUES (4626,0,0,1000,19122,145); -- Erle: coursers_pugio
INSERT INTO `mob_droplist` VALUES (4627,0,0,1000,2808,185); -- Tiffenotte: vial_of_ebon_pigment
INSERT INTO `mob_droplist` VALUES (4627,0,0,1000,2809,108); -- Tiffenotte: vial_of_furia_pigment
INSERT INTO `mob_droplist` VALUES (4628,0,0,1000,2814,100); -- Demoiselle_Desolee: aptant_of_bellum
INSERT INTO `mob_droplist` VALUES (4629,0,0,1000,19120,197); -- Emela-ntouka: avis
INSERT INTO `mob_droplist` VALUES (4630,0,0,1000,2837,114); -- Ratatoskr: ratatoskr_pelt
INSERT INTO `mob_droplist` VALUES (4631,0,0,1000,17970,100); -- Centipedal_Centruroides: lyft_tabar
INSERT INTO `mob_droplist` VALUES (4632,0,0,1000,18608,100); -- Hemodrosophila: atesh_pole
INSERT INTO `mob_droplist` VALUES (4633,0,0,1000,2819,312); -- Muq_Shabeel: aptant_of_fyrst
INSERT INTO `mob_droplist` VALUES (4633,0,0,1000,2821,241); -- Muq_Shabeel: aptant_of_haelan
INSERT INTO `mob_droplist` VALUES (4634,0,0,1000,2828,229); -- Herensugue: herensugue_skin
INSERT INTO `mob_droplist` VALUES (4635,0,0,1000,2819,100); -- Came-cruse: aptant_of_fyrst
INSERT INTO `mob_droplist` VALUES (4635,0,0,1000,2822,100); -- Came-cruse: aptant_of_secan
INSERT INTO `mob_droplist` VALUES (4636,0,0,1000,2810,1000); -- Scylla: vial_of_ebur_pigment
INSERT INTO `mob_droplist` VALUES (4636,0,0,1000,2755,416); -- Scylla: ruszor_hide
INSERT INTO `mob_droplist` VALUES (4636,0,0,1000,2755,416); -- Scylla: ruszor_hide
INSERT INTO `mob_droplist` VALUES (4636,0,0,1000,2824,528); -- Scylla: square_of_shagreen
INSERT INTO `mob_droplist` VALUES (4636,0,0,1000,2824,528); -- Scylla: square_of_shagreen
INSERT INTO `mob_droplist` VALUES (4636,0,0,1000,1311,213); -- Scylla: piece_of_oxblood
INSERT INTO `mob_droplist` VALUES (4636,0,0,1000,1312,34); -- Scylla: piece_of_angel_skin
INSERT INTO `mob_droplist` VALUES (4636,0,0,1000,19126,191); -- Scylla: papilio_kirpan
INSERT INTO `mob_droplist` VALUES (4637,0,0,1000,19161,100); -- Prince_Orobas: lyft_claymore
INSERT INTO `mob_droplist` VALUES (4638,0,0,1000,18609,76); -- Tikbalang: lyft_pole
INSERT INTO `mob_droplist` VALUES (4639,0,0,1000,2858,1000); -- Buarainech: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4639,0,0,1000,2858,608); -- Buarainech: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4639,0,0,1000,2858,608); -- Buarainech: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4639,0,0,1000,2275,560); -- Buarainech: scintillant_ingot
INSERT INTO `mob_droplist` VALUES (4639,0,0,1000,747,112); -- Buarainech: orichalcum_ingot
INSERT INTO `mob_droplist` VALUES (4639,0,0,1000,2859,526); -- Buarainech: chunk_of_cobalt_ore
INSERT INTO `mob_droplist` VALUES (4639,0,0,1000,19307,448); -- Buarainech: blunt_lance
INSERT INTO `mob_droplist` VALUES (4639,0,0,1000,11411,216); -- Buarainech: shrewd_pumps
INSERT INTO `mob_droplist` VALUES (4640,0,0,1000,2818,152); -- Citadel_Pipistrelles: aptant_of_ishis
INSERT INTO `mob_droplist` VALUES (4640,0,0,1000,2814,81); -- Citadel_Pipistrelles: aptant_of_bellum
INSERT INTO `mob_droplist` VALUES (4641,0,0,1000,2858,1000); -- Elatha: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4641,0,0,1000,2858,598); -- Elatha: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4641,0,0,1000,2858,598); -- Elatha: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4641,0,0,1000,2275,443); -- Elatha: scintillant_ingot
INSERT INTO `mob_droplist` VALUES (4641,0,0,1000,747,82); -- Elatha: orichalcum_ingot
INSERT INTO `mob_droplist` VALUES (4641,0,0,1000,2859,563); -- Elatha: chunk_of_cobalt_ore
INSERT INTO `mob_droplist` VALUES (4641,0,0,1000,19162,519); -- Elatha: dull_claymore
INSERT INTO `mob_droplist` VALUES (4641,0,0,1000,15057,272); -- Elatha: brictas_cuffs
INSERT INTO `mob_droplist` VALUES (4642,0,0,1000,2818,177); -- Abatwa: aptant_of_ishis
INSERT INTO `mob_droplist` VALUES (4642,0,0,1000,2822,127); -- Abatwa: aptant_of_secan
INSERT INTO `mob_droplist` VALUES (4643,0,0,1000,2858,1000); -- Lugh: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4643,0,0,1000,2858,727); -- Lugh: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4643,0,0,1000,2858,727); -- Lugh: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4643,0,0,1000,2275,546); -- Lugh: scintillant_ingot
INSERT INTO `mob_droplist` VALUES (4643,0,0,1000,747,86); -- Lugh: orichalcum_ingot
INSERT INTO `mob_droplist` VALUES (4643,0,0,1000,2859,572); -- Lugh: chunk_of_cobalt_ore
INSERT INTO `mob_droplist` VALUES (4643,0,0,1000,17767,513); -- Lugh: chipped_scimitar
INSERT INTO `mob_droplist` VALUES (4643,0,0,1000,11410,250); -- Lugh: setantas_ledelsens
INSERT INTO `mob_droplist` VALUES (4644,0,0,1000,2858,1000); -- Ethniu: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4644,0,0,1000,2858,614); -- Ethniu: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4644,0,0,1000,2858,614); -- Ethniu: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4644,0,0,1000,2275,531); -- Ethniu: scintillant_ingot
INSERT INTO `mob_droplist` VALUES (4644,0,0,1000,747,117); -- Ethniu: orichalcum_ingot
INSERT INTO `mob_droplist` VALUES (4644,0,0,1000,2859,510); -- Ethniu: chunk_of_cobalt_ore
INSERT INTO `mob_droplist` VALUES (4644,0,0,1000,19128,517); -- Ethniu: edgeless_knife
INSERT INTO `mob_droplist` VALUES (4644,0,0,1000,16376,241); -- Ethniu: bahram_cuisses
INSERT INTO `mob_droplist` VALUES (4645,0,0,1000,2813,59); -- Laelaps: aptant_of_durus
INSERT INTO `mob_droplist` VALUES (4645,0,0,1000,2821,118); -- Laelaps: aptant_of_haelan
INSERT INTO `mob_droplist` VALUES (4646,0,0,1000,2858,1000); -- Tethra: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4646,0,0,1000,2858,554); -- Tethra: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4646,0,0,1000,2858,554); -- Tethra: wolfram_steel_ingot
INSERT INTO `mob_droplist` VALUES (4646,0,0,1000,2275,401); -- Tethra: scintillant_ingot
INSERT INTO `mob_droplist` VALUES (4646,0,0,1000,747,108); -- Tethra: orichalcum_ingot
INSERT INTO `mob_droplist` VALUES (4646,0,0,1000,2859,534); -- Tethra: chunk_of_cobalt_ore
INSERT INTO `mob_droplist` VALUES (4646,0,0,1000,18617,408); -- Tethra: cracked_staff
INSERT INTO `mob_droplist` VALUES (4646,0,0,1000,16302,191); -- Tethra: bloodbead_gorget
INSERT INTO `mob_droplist` VALUES (4647,0,0,1000,18453,100); -- GrandGoule: unshomaru

-- Loot for NMs that already exist in the base data. Re-run after a base mob_groups reimport.
UPDATE `mob_groups` SET dropid=4607 WHERE groupid=11003 AND zoneid=81; -- Goblintrap
UPDATE `mob_groups` SET dropid=4609 WHERE groupid=10988 AND zoneid=82; -- Drumskull_Zogdregg
UPDATE `mob_groups` SET dropid=4613 WHERE groupid=13812 AND zoneid=83; -- Judgmental_Julika
UPDATE `mob_groups` SET dropid=4614 WHERE groupid=13813 AND zoneid=83; -- Warabouc
UPDATE `mob_groups` SET dropid=4620 WHERE groupid=13722 AND zoneid=89; -- Sarcopsylla
UPDATE `mob_groups` SET dropid=4622 WHERE groupid=13726 AND zoneid=90; -- Croque-Mitaine
UPDATE `mob_groups` SET dropid=4623 WHERE groupid=13727 AND zoneid=90; -- Nommo
UPDATE `mob_groups` SET dropid=4624 WHERE groupid=13756 AND zoneid=91; -- Delicieuse_Delphine
UPDATE `mob_groups` SET dropid=4629 WHERE groupid=13752 AND zoneid=96; -- Emela-ntouka
UPDATE `mob_groups` SET dropid=4630 WHERE groupid=13751 AND zoneid=96; -- Ratatoskr
UPDATE `mob_groups` SET dropid=4633 WHERE groupid=5162 AND zoneid=97; -- Muq_Shabeel
UPDATE `mob_groups` SET dropid=4634 WHERE groupid=13781 AND zoneid=98; -- Herensugue
-- Tikbalang shares Cointeach's group (7409) in the base data; give it its own so Cointeach keeps no drops.
DELETE FROM `mob_groups` WHERE groupid=32123 AND zoneid=137;
INSERT INTO `mob_groups` VALUES (32123,763,137,1,0,4638,0,0,79,80,0);
UPDATE `mob_spawn_points` SET groupid=32123 WHERE mobid=17338559;
UPDATE `mob_groups` SET dropid=4639 WHERE groupid=13773 AND zoneid=164; -- Buarainech
UPDATE `mob_groups` SET dropid=4640 WHERE groupid=13775 AND zoneid=164; -- Citadel_Pipistrelles
UPDATE `mob_groups` SET dropid=4641 WHERE groupid=13774 AND zoneid=164; -- Elatha
UPDATE `mob_groups` SET dropid=4642 WHERE groupid=13761 AND zoneid=171; -- Abatwa
UPDATE `mob_groups` SET dropid=4643 WHERE groupid=13762 AND zoneid=171; -- Lugh
UPDATE `mob_groups` SET dropid=4645 WHERE groupid=13817 AND zoneid=175; -- Laelaps

-- Corrections to NMs that already had drops. Steal rows (droptype 2) are left alone.
-- Melusine used drop list 2797, shared with other mobs.
DELETE FROM `mob_droplist` WHERE dropid=4648;
INSERT INTO `mob_droplist` VALUES (4648,0,0,1000,2808,100); -- Melusine: vial_of_ebon_pigment
INSERT INTO `mob_droplist` VALUES (4648,0,0,1000,2809,100); -- Melusine: vial_of_furia_pigment
UPDATE `mob_groups` SET dropid=4648 WHERE groupid=11001 AND zoneid=81;
-- Myradrosh used drop list 560, shared with other mobs.
DELETE FROM `mob_droplist` WHERE dropid=4649;
INSERT INTO `mob_droplist` VALUES (4649,0,0,1000,11342,175); -- Myradrosh: restorer_cloak
UPDATE `mob_groups` SET dropid=4649 WHERE groupid=11002 AND zoneid=81;
DELETE FROM `mob_droplist` WHERE dropid=3230 AND itemid=15817 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (3230,0,0,1000,15817,410); -- Skogs_Fru: ecphoria_ring
DELETE FROM `mob_droplist` WHERE dropid=3230 AND itemid=2506 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (3230,0,0,1000,2506,590); -- Skogs_Fru: ladybug_wing
DELETE FROM `mob_droplist` WHERE dropid=2736 AND itemid=16173 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (2736,0,0,1000,16173,453); -- Pallas: pallass_shield
DELETE FROM `mob_droplist` WHERE dropid=4557 AND itemid=18767 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (4557,0,0,1000,18767,154); -- Chaneque: birdbanes
DELETE FROM `mob_droplist` WHERE dropid=2034 AND itemid=18445 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (2034,0,0,1000,18445,269); -- La_Velue: amakura
DELETE FROM `mob_droplist` WHERE dropid=1187 AND itemid=17959 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (1187,0,0,1000,17959,172); -- Gloomanita: viperine_pick
DELETE FROM `mob_droplist` WHERE dropid=1932 AND itemid=2524 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (1932,0,0,1000,2524,492); -- Kinepikwa: peiste_stinger
DELETE FROM `mob_droplist` WHERE dropid=1932 AND itemid=2523 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (1932,0,0,1000,2523,33); -- Kinepikwa: peiste_skin
DELETE FROM `mob_droplist` WHERE dropid=4565 AND itemid=15851 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (4565,0,0,1000,15851,77); -- Lamina: kushas_ring
DELETE FROM `mob_droplist` WHERE dropid=1941 AND itemid=2513 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (1941,0,0,1000,2513,145); -- Kirtimukha: rafflesia_vine
DELETE FROM `mob_droplist` WHERE dropid=1941 AND itemid=18428 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (1941,0,0,1000,18428,226); -- Kirtimukha: kogitsunemaru
DELETE FROM `mob_droplist` WHERE dropid=330 AND itemid=15013 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (330,0,0,1000,15013,519); -- Bloodlapper: vicious_mufflers
DELETE FROM `mob_droplist` WHERE dropid=4583 AND itemid=11497 AND droptype=0;
INSERT INTO `mob_droplist` VALUES (4583,0,0,1000,11497,333); -- Morille_Mortelle: spurrer_beret

-- Behaviour data: immunities, spell lists, single-move TP lists, Rafflesia skills
DELETE FROM `mob_skill_lists` WHERE skill_list_id IN (1195,1196,1197);
INSERT INTO `mob_skill_lists` VALUES ('Voirloup',1195,2175);
INSERT INTO `mob_skill_lists` VALUES ('Delicieuse_Delphine',1196,316);
INSERT INTO `mob_skill_lists` VALUES ('Lamina',1197,2210);
UPDATE `mob_pools` SET skill_list_id = 1195 WHERE poolid = 6760; -- Voirloup
UPDATE `mob_pools` SET skill_list_id = 1196 WHERE poolid = 4702; -- Delicieuse Delphine
UPDATE `mob_pools` SET skill_list_id = 1197 WHERE poolid = 2369; -- Lamina
UPDATE `mob_pools` SET immunity = 23 WHERE poolid = 4883; -- Sarcopsylla
UPDATE `mob_pools` SET immunity = 147 WHERE poolid = 3501; -- Scitalis
UPDATE `mob_pools` SET immunity = 87 WHERE poolid = 4680; -- Sugaar
UPDATE `mob_pools` SET immunity = 7 WHERE poolid = 2369; -- Lamina
UPDATE `mob_pools` SET immunity = 16 WHERE poolid = 4653; -- Drumskull
UPDATE `mob_pools` SET immunity = 17 WHERE poolid = 1790; -- Graoully
DELETE FROM `mob_spell_lists` WHERE spell_list_id = 402;
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,58,4,255);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,101,22,255);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,149,17,41);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,150,42,63);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,151,64,73);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,152,74,88);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,153,89,255);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,179,32,56);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,180,57,70);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,181,71,255);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,206,50,255);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,236,22,50);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,250,20,255);
INSERT INTO `mob_spell_lists` VALUES ('Melusine',402,258,7,255);
UPDATE `mob_pools` SET mJob = 4, spellList = 402 WHERE poolid = 4657; -- Melusine
UPDATE `mob_pools` SET spellList = 207 WHERE poolid = 792; -- Coquecigrue
-- lists 207 and 806 already name these; the rows were commented out in mob_skills
DELETE FROM `mob_skills` WHERE mob_skill_id IN (2163,2164,2165,2166);
INSERT INTO `mob_skills` VALUES (2163,1549,'seedspray',0,11.5,2000,1500,4,0,0,0,0,0,0);
INSERT INTO `mob_skills` VALUES (2164,1550,'viscid_emission',4,10.0,2000,1500,4,0,0,0,0,0,0);
INSERT INTO `mob_skills` VALUES (2165,1551,'rotten_stench',1,7.0,2000,1500,4,0,0,0,0,0,0);
INSERT INTO `mob_skills` VALUES (2166,1552,'floral_bouquet',1,10.0,2000,1500,4,0,0,0,0,0,0);

-- ==== NM stat, flag and row-sharing corrections ====
-- Tikbalang gets its own pool: Tauri family, MNK/WAR, taurus model and moves
DELETE FROM `mob_pools` WHERE poolid=7205;
INSERT INTO `mob_pools` VALUES (7205,'Tikbalang','Tikbalang',240,0x0000500500000000000000000000000000000000,2,1,1,380,100,0,1,1,0,2,7,0,579,131,0,0,0,1,0,240);
UPDATE `mob_groups` SET poolid=7205 WHERE groupid=32123 AND zoneid=137; -- Tikbalang
-- Zirnitra gets its own group and pool so Greater Amphipteres keep their stats and loot
DELETE FROM `mob_groups` WHERE groupid=32124 AND zoneid=137;
INSERT INTO `mob_groups` VALUES (32124,4915,137,1,0,4650,0,0,84,85,0);
UPDATE `mob_spawn_points` SET groupid=32124 WHERE mobid=17338585; -- Zirnitra
DELETE FROM `mob_droplist` WHERE dropid=4650;
INSERT INTO `mob_droplist` VALUES (4650,0,0,1000,2810,1000); -- Zirnitra: vial_of_ebur_pigment
INSERT INTO `mob_droplist` VALUES (4650,0,0,1000,2810,344); -- Zirnitra: vial_of_ebur_pigment
INSERT INTO `mob_droplist` VALUES (4650,0,0,1000,2750,719); -- Zirnitra: amphiptere_hide
INSERT INTO `mob_droplist` VALUES (4650,0,0,1000,2750,719); -- Zirnitra: amphiptere_hide
INSERT INTO `mob_droplist` VALUES (4650,0,0,1000,2823,584); -- Zirnitra: iridium_ingot
INSERT INTO `mob_droplist` VALUES (4650,0,0,1000,2823,584); -- Zirnitra: iridium_ingot
INSERT INTO `mob_droplist` VALUES (4650,0,0,1000,2823,584); -- Zirnitra: iridium_ingot
INSERT INTO `mob_droplist` VALUES (4650,0,0,1000,647,391); -- Zirnitra: chunk_of_molybdenum_ore
INSERT INTO `mob_droplist` VALUES (4650,0,0,1000,19236,316); -- Zirnitra: hightail_bullet
DELETE FROM `mob_spell_lists` WHERE spell_list_id IN (403,404);
INSERT INTO `mob_spell_lists` VALUES ('Zirnitra',403,359,75,255); -- silencega
INSERT INTO `mob_spell_lists` VALUES ('Drumskull_Zogdregg',404,191,1,255); -- stonega III
UPDATE `mob_pools` SET spellList=403, hasSpellScript=0, aggro=1, mobType=mobType|2 WHERE poolid=4915; -- Zirnitra
UPDATE `mob_pools` SET spellList=404 WHERE poolid=4653; -- Drumskull Zogdregg
-- Pallas gets its own pool so the Upper Delkfutt Tower Pallas is unchanged
DELETE FROM `mob_pools` WHERE poolid=7206;
INSERT INTO `mob_pools` VALUES (7206,'Pallas','Pallas',126,0x0000830200000000000000000000000000000000,9,9,5,240,100,0,1,0,1,2,0,0,0,3,0,0,0,1,0,126);
UPDATE `mob_groups` SET poolid=7206 WHERE groupid=3351 AND zoneid=(17117250>>12)&4095; -- Pallas
UPDATE `mob_pools` SET modelid=0x01001D0814111421143114411451CF6100700000 WHERE poolid=5144; -- Elatha
-- Level, HP/MP, look and flags, from LandSandBoat
UPDATE `mob_groups` SET minLevel=77, maxLevel=77 WHERE groupid=13775 AND zoneid=164; -- Citadel_Pipistrelles
UPDATE `mob_groups` SET minLevel=68, maxLevel=68, HP=12000 WHERE groupid=5255 AND zoneid=98; -- Coquecigrue
UPDATE `mob_groups` SET minLevel=78, maxLevel=78 WHERE groupid=13726 AND zoneid=90; -- Croque-mitaine
UPDATE `mob_groups` SET HP=9000 WHERE groupid=13756 AND zoneid=91; -- Delicieuse_Delphine
UPDATE `mob_groups` SET minLevel=52, maxLevel=52 WHERE groupid=13752 AND zoneid=96; -- Emela-ntouka
UPDATE `mob_groups` SET minLevel=90, maxLevel=90 WHERE groupid=7449 AND zoneid=137; -- Graoully
UPDATE `mob_groups` SET minLevel=63, maxLevel=64, HP=5500 WHERE groupid=13781 AND zoneid=98; -- Herensugue
UPDATE `mob_groups` SET minLevel=78, maxLevel=78 WHERE groupid=13817 AND zoneid=175; -- Laelaps
UPDATE `mob_groups` SET HP=6525 WHERE groupid=4417 AND zoneid=91; -- Lamina
UPDATE `mob_groups` SET minLevel=73, maxLevel=73 WHERE groupid=11001 AND zoneid=81; -- Melusine
UPDATE `mob_groups` SET minLevel=72, maxLevel=72, HP=9000 WHERE groupid=5162 AND zoneid=97; -- Muq_Shabeel
UPDATE `mob_groups` SET minLevel=53, maxLevel=53 WHERE groupid=11002 AND zoneid=81; -- Myradrosh
UPDATE `mob_groups` SET minLevel=88, maxLevel=88, HP=11075 WHERE groupid=13727 AND zoneid=90; -- Nommo
UPDATE `mob_groups` SET minLevel=83, maxLevel=83, HP=14000 WHERE groupid=3351 AND zoneid=83; -- Pallas
UPDATE `mob_groups` SET minLevel=55 WHERE groupid=13751 AND zoneid=96; -- Ratatoskr
UPDATE `mob_groups` SET minLevel=72, HP=7860, MP=7000 WHERE groupid=13722 AND zoneid=89; -- Sarcopsylla
UPDATE `mob_groups` SET minLevel=83, maxLevel=83, HP=10800 WHERE groupid=4142 AND zoneid=89; -- Scitalis
UPDATE `mob_groups` SET minLevel=83, maxLevel=83, HP=17000 WHERE groupid=13725 AND zoneid=90; -- Sugaar
UPDATE `mob_groups` SET minLevel=83, maxLevel=83 WHERE groupid=32123 AND zoneid=137; -- Tikbalang
UPDATE `mob_groups` SET minLevel=85, HP=20000, MP=20000 WHERE groupid=32124 AND zoneid=137; -- Zirnitra
UPDATE `mob_pools` SET `immunity`=7 WHERE poolid=4697; -- Abatwa
UPDATE `mob_pools` SET `animationsub`=8, `entityFlags`=641, `immunity`=7 WHERE poolid=5731; -- Belladonna
UPDATE `mob_pools` SET `name_prefix`=32, `immunity`=7 WHERE poolid=5143; -- Buarainech
UPDATE `mob_pools` SET `name_prefix`=0, `animationsub`=8, `entityFlags`=129 WHERE poolid=5546; -- Chaneque
UPDATE `mob_pools` SET `name_prefix`=64, `animationsub`=8 WHERE poolid=5145; -- Citadel_Pipistrelles
UPDATE `mob_pools` SET `modelid`=0x0000200100000000000000000000000000000000, `animationsub`=8, `entityFlags`=649, `immunity`=23, `aggro`=1 WHERE poolid=792; -- Coquecigrue
UPDATE `mob_pools` SET `modelid`=0x0000280100000000000000000000000000000000, `immunity`=7, `mobType`=2 WHERE poolid=4681; -- Croque-mitaine
UPDATE `mob_pools` SET `immunity`=39 WHERE poolid=4702; -- Delicieuse_Delphine
UPDATE `mob_pools` SET `name_prefix`=32, `entityFlags`=153, `mobType`=2 WHERE poolid=4653; -- Drumskull
UPDATE `mob_pools` SET `immunity`=1, `aggro`=1 WHERE poolid=1151; -- Dyinyinga
UPDATE `mob_pools` SET `name_prefix`=32, `immunity`=7 WHERE poolid=5144; -- Elatha
UPDATE `mob_pools` SET `name_prefix`=0, `entityFlags`=1153, `immunity`=7 WHERE poolid=4706; -- Emela-ntouka
UPDATE `mob_pools` SET `immunity`=7, `mobType`=3 WHERE poolid=4655; -- Goblintrap
UPDATE `mob_pools` SET `modelid`=0x0000A50100000000000000000000000000000000, `entityFlags`=131, `immunity`=23, `aggro`=1 WHERE poolid=1790; -- Graoully
UPDATE `mob_pools` SET `name_prefix`=32, `immunity`=7 WHERE poolid=5151; -- Herensugue
UPDATE `mob_pools` SET `name_prefix`=32, `entityFlags`=153, `immunity`=39 WHERE poolid=5725; -- Hyakinthos
UPDATE `mob_pools` SET `name_prefix`=32, `animationsub`=8 WHERE poolid=5171; -- Judgmental_Julika
UPDATE `mob_pools` SET `name_prefix`=32, `animationsub`=4 WHERE poolid=2251; -- Kinepikwa
UPDATE `mob_pools` SET `name_prefix`=32, `mobType`=2 WHERE poolid=4869; -- Kotan-kor_Kamuy
UPDATE `mob_pools` SET `name_prefix`=32, `immunity`=7 WHERE poolid=5177; -- Laelaps
UPDATE `mob_pools` SET `animationsub`=8 WHERE poolid=2369; -- Lamina
UPDATE `mob_pools` SET `name_prefix`=32, `immunity`=23, `mobType`=10, `true_detection`=1 WHERE poolid=4696; -- Lugh
UPDATE `mob_pools` SET `sJob`=4, `name_prefix`=32, `animationsub`=8, `entityFlags`=537, `immunity`=23, `mobType`=2 WHERE poolid=4657; -- Melusine
UPDATE `mob_pools` SET `modelid`=0x0000C60800000000000000000000000000000000, `animationsub`=16, `entityFlags`=131, `immunity`=7, `aggro`=1 WHERE poolid=2772; -- Muq_Shabeel
UPDATE `mob_pools` SET `entityFlags`=129, `immunity`=23, `mobType`=3 WHERE poolid=4658; -- Myradrosh
UPDATE `mob_pools` SET `immunity`=7, `mobType`=2 WHERE poolid=4682; -- Nommo
UPDATE `mob_pools` SET `name_prefix`=32, `entityFlags`=157 WHERE poolid=7206; -- Pallas
UPDATE `mob_pools` SET `name_prefix`=0, `immunity`=7 WHERE poolid=4710; -- Ramponneau
UPDATE `mob_pools` SET `name_prefix`=32, `entityFlags`=153, `immunity`=7 WHERE poolid=4707; -- Ratatoskr
UPDATE `mob_pools` SET `mJob`=6, `animationsub`=8, `entityFlags`=643, `true_detection`=0 WHERE poolid=4883; -- Sarcopsylla
UPDATE `mob_pools` SET `name_prefix`=32, `mobType`=2 WHERE poolid=4680; -- Sugaar
UPDATE `mob_pools` SET `cmbDelay`=480 WHERE poolid=4264; -- Vulkodlac
UPDATE `mob_pools` SET `immunity`=7 WHERE poolid=5172; -- Warabouc
UPDATE `mob_pools` SET `mJob`=3, `sJob`=3, `name_prefix`=34, `animationsub`=5, `entityFlags`=155, `immunity`=393, `links`=1, `true_detection`=1 WHERE poolid=4915; -- Zirnitra
