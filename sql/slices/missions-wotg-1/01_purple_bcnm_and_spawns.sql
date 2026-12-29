-- Slice: missions-wotg-1
-- WotG07 Purple, The New Black BCNM + Halphas/Xarcabard spawn fixes
-- Sources:
--   BCNM 2721: landsandboat sql/bcnm_info.sql + docs/battlefield_ids.txt
--   Galarhigg 17125681-83: sql/mob_spawn_points.sql (already present; wired into bcnm_battlefield)
--   Count Halphas / Dark Demon coords: landsandboat data/zones/beaucedine_glacier_s/mobs.yaml
--   Xarcabard fork NPC 17339038 pos: LSB 50_Fork_in_the_Road.lua !pos -108.315 -25.605 -52.978

-- Purple, The New Black (zone 85 La Vaule [S])
INSERT INTO `bcnm_info` VALUES (2721,85,'purple_the_new_black','Shitstain',1,18,1800,99,6,0,5)
  ON DUPLICATE KEY UPDATE
    `zoneId`=VALUES(`zoneId`),
    `name`=VALUES(`name`),
    `timeLimit`=VALUES(`timeLimit`),
    `levelCap`=VALUES(`levelCap`),
    `partySize`=VALUES(`partySize`),
    `lootDropId`=VALUES(`lootDropId`),
    `rules`=VALUES(`rules`);

-- One Galarhigg per battlefield instance (LSB purple_the_new_black.lua)
DELETE FROM `bcnm_battlefield` WHERE `bcnmId` = 2721;
INSERT INTO `bcnm_battlefield` VALUES (2721,1,17125681,3); -- Galarhigg (instance 1)
INSERT INTO `bcnm_battlefield` VALUES (2721,2,17125682,3); -- Galarhigg (instance 2)
INSERT INTO `bcnm_battlefield` VALUES (2721,3,17125683,3); -- Galarhigg (instance 3)

-- M19 Count Halphas + adds: move off (0,0,0) so they load (AGENTS.md)
UPDATE `mob_spawn_points` SET `pos_x`=-20.189, `pos_y`=-41.394, `pos_z`=-213.315, `pos_rot`=12 WHERE `mobid`=17334540; -- Count_Halphas
UPDATE `mob_spawn_points` SET `pos_x`=-17.114, `pos_y`=-40.808, `pos_z`=-220.306, `pos_rot`=107 WHERE `mobid`=17334541; -- Dark_Demon
UPDATE `mob_spawn_points` SET `pos_x`=-18.286, `pos_y`=-40.459, `pos_z`=-222.663, `pos_rot`=171 WHERE `mobid`=17334542; -- Dark_Demon
UPDATE `mob_spawn_points` SET `pos_x`=-19.509, `pos_y`=-40.302, `pos_z`=-223.518, `pos_rot`=196 WHERE `mobid`=17334543; -- Dark_Demon
UPDATE `mob_spawn_points` SET `pos_x`=-16.621, `pos_y`=-40.392, `pos_z`=-222.532, `pos_rot`=156 WHERE `mobid`=17334544; -- Dark_Demon

-- M50 Xarcabard dawndrop NPC was at (0,0,0); LSB fork pos
UPDATE `npc_list` SET `pos_x`=-108.315, `pos_y`=-25.605, `pos_z`=-52.978, `pos_rot`=0 WHERE `npcid`=17339038; -- no_name_8 / fork
