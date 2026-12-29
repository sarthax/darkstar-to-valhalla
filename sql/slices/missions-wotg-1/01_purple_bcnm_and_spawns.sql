-- Slice: missions-wotg-1
-- Spawn/NPC coordinate fixes only. BCNM 2721 rows live in sql/bcnm_info.sql and
-- sql/bcnm_battlefield.sql (DBtool imports sql/*.sql dumps, not sql/slices/).
-- Sources: LSB Beaucedine [S] mobs.yaml; LSB 50_Fork_in_the_Road.lua fork pos

-- M19 Count Halphas + adds: move off (0,0,0) so they load (AGENTS.md)
UPDATE `mob_spawn_points` SET `pos_x`=-20.189, `pos_y`=-41.394, `pos_z`=-213.315, `pos_rot`=12 WHERE `mobid`=17334540; -- Count_Halphas
UPDATE `mob_spawn_points` SET `pos_x`=-17.114, `pos_y`=-40.808, `pos_z`=-220.306, `pos_rot`=107 WHERE `mobid`=17334541; -- Dark_Demon
UPDATE `mob_spawn_points` SET `pos_x`=-18.286, `pos_y`=-40.459, `pos_z`=-222.663, `pos_rot`=171 WHERE `mobid`=17334542; -- Dark_Demon
UPDATE `mob_spawn_points` SET `pos_x`=-19.509, `pos_y`=-40.302, `pos_z`=-223.518, `pos_rot`=196 WHERE `mobid`=17334543; -- Dark_Demon
UPDATE `mob_spawn_points` SET `pos_x`=-16.621, `pos_y`=-40.392, `pos_z`=-222.532, `pos_rot`=156 WHERE `mobid`=17334544; -- Dark_Demon

-- M50 Xarcabard dawndrop NPC was at (0,0,0); LSB fork pos
UPDATE `npc_list` SET `pos_x`=-108.315, `pos_y`=-25.605, `pos_z`=-52.978, `pos_rot`=0 WHERE `npcid`=17339038; -- no_name_8 / fork
