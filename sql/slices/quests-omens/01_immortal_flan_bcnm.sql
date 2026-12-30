-- Omens (BLU AF2) BCNM 1122 — Immortal Flan (LSB ee1f794 party-scale set)
-- Sources (LSB ee1f794):
--   Entity ids + coords → data/zones/navukgo_execution_chamber/mobs.yaml
--     Area1: 17039374-17039379  Area2: 17039381-17039386  Area3: 17039388-17039393
--     (gaps 17039380/87 are Pudding_Master — not Omens)
--   Pool 2063 Immortal_Flan → sql/mob_pools.sql (existing; not modified)
--   Group 2156 (pool 2063, zone 64) → sql/mob_groups.sql (existing; not modified)
--   bcnm_info 1122 'omens' already in sql/bcnm_info.sql
-- Conditions (src/map/battlefield.h):
--   3 = SPAWNED_AT_START|WIN_REQUIREMENT (primary flan)
--   0 = registered, not auto-spawned, not win-req (party-scale extras; spawned in omens.lua)
-- Why not condition 2 for extras: unspawned WIN_REQUIREMENT mobs softlock
--   allEnemiesDefeated() in battlefield.cpp (never enter DeathState).
-- IDs were free in Valhalla npc_list + mob_spawn_points (no Valhalla row changed).

-- Area 1
INSERT INTO `mob_spawn_points` VALUES (17039374,'Immortal_Flan','Immortal Flan',2156,384.000,-116.500,383.000,128);
INSERT INTO `mob_spawn_points` VALUES (17039375,'Immortal_Flan','Immortal Flan',2156,384.000,-116.500,374.000,128);
INSERT INTO `mob_spawn_points` VALUES (17039376,'Immortal_Flan','Immortal Flan',2156,382.000,-116.500,390.000,128);
INSERT INTO `mob_spawn_points` VALUES (17039377,'Immortal_Flan','Immortal Flan',2156,382.000,-116.500,368.000,128);
INSERT INTO `mob_spawn_points` VALUES (17039378,'Immortal_Flan','Immortal Flan',2156,378.000,-116.500,394.000,128);
INSERT INTO `mob_spawn_points` VALUES (17039379,'Immortal_Flan','Immortal Flan',2156,378.000,-116.500,366.000,128);
-- Area 2
INSERT INTO `mob_spawn_points` VALUES (17039381,'Immortal_Flan','Immortal Flan',2156,-16.212,-16.434,-17.053,128);
INSERT INTO `mob_spawn_points` VALUES (17039382,'Immortal_Flan','Immortal Flan',2156,-16.212,-16.434,-26.053,128);
INSERT INTO `mob_spawn_points` VALUES (17039383,'Immortal_Flan','Immortal Flan',2156,-18.712,-16.434,-10.053,128);
INSERT INTO `mob_spawn_points` VALUES (17039384,'Immortal_Flan','Immortal Flan',2156,-18.712,-16.434,-32.053,128);
INSERT INTO `mob_spawn_points` VALUES (17039385,'Immortal_Flan','Immortal Flan',2156,-22.712,-16.434,-6.053,128);
INSERT INTO `mob_spawn_points` VALUES (17039386,'Immortal_Flan','Immortal Flan',2156,-22.712,-16.434,-34.053,128);
-- Area 3
INSERT INTO `mob_spawn_points` VALUES (17039388,'Immortal_Flan','Immortal Flan',2156,384.269,83.596,-417.301,128);
INSERT INTO `mob_spawn_points` VALUES (17039389,'Immortal_Flan','Immortal Flan',2156,384.269,83.596,-426.301,128);
INSERT INTO `mob_spawn_points` VALUES (17039390,'Immortal_Flan','Immortal Flan',2156,382.269,83.596,-410.301,128);
INSERT INTO `mob_spawn_points` VALUES (17039391,'Immortal_Flan','Immortal Flan',2156,382.269,83.596,-432.301,128);
INSERT INTO `mob_spawn_points` VALUES (17039392,'Immortal_Flan','Immortal Flan',2156,378.269,83.596,-406.301,128);
INSERT INTO `mob_spawn_points` VALUES (17039393,'Immortal_Flan','Immortal Flan',2156,378.269,83.596,-434.301,128);

-- Primaries (spawn at start + win requirement)
INSERT INTO `bcnm_battlefield` VALUES (1122,1,17039374,3);
INSERT INTO `bcnm_battlefield` VALUES (1122,2,17039381,3);
INSERT INTO `bcnm_battlefield` VALUES (1122,3,17039388,3);
-- Party-scale extras (LSB spawned=false; omens.lua SpawnMob by player count)
INSERT INTO `bcnm_battlefield` VALUES (1122,1,17039375,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,1,17039376,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,1,17039377,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,1,17039378,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,1,17039379,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,2,17039382,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,2,17039383,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,2,17039384,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,2,17039385,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,2,17039386,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,3,17039389,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,3,17039390,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,3,17039391,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,3,17039392,0);
INSERT INTO `bcnm_battlefield` VALUES (1122,3,17039393,0);
