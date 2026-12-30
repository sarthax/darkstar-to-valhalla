-- Omens (BLU AF2) BCNM 1122 — Immortal Flan (solo: one flan per battlefield area)
-- Sources (LSB ee1f794):
--   Entity ids + coords → data/zones/navukgo_execution_chamber/mobs.yaml
--     17039374 / 17039381 / 17039388 (primary flan per area; extras are party-scaled in LSB)
--   Pool 2063 Immortal_Flan → sql/mob_pools.sql (existing Valhalla row; not modified)
--   Group 2156 (pool 2063, zone 64) → sql/mob_groups.sql (existing; not modified)
--   bcnm_info 1122 'omens' already in sql/bcnm_info.sql
-- IDs 17039374/81/88 were free in Valhalla npc_list + mob_spawn_points (no Valhalla row changed).

INSERT INTO `mob_spawn_points` VALUES (17039374,'Immortal_Flan','Immortal Flan',2156,384.000,-116.500,383.000,128);
INSERT INTO `mob_spawn_points` VALUES (17039381,'Immortal_Flan','Immortal Flan',2156,-16.212,-16.434,-17.053,128);
INSERT INTO `mob_spawn_points` VALUES (17039388,'Immortal_Flan','Immortal Flan',2156,384.269,83.596,-417.301,128);

INSERT INTO `bcnm_battlefield` VALUES (1122,1,17039374,3);
INSERT INTO `bcnm_battlefield` VALUES (1122,2,17039381,3);
INSERT INTO `bcnm_battlefield` VALUES (1122,3,17039388,3);
