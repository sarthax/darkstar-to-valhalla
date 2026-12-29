-- Quests WS-2: move Annals NMs off (0,0,0) / invalid coords onto their ???.
-- Coords from sql/npc_list.sql qm rows matched to LSB !pos headers.
-- Mob ids from sql/mob_spawn_points.sql.

UPDATE `mob_spawn_points` SET pos_x = 52.761, pos_y = -0.999, pos_z = 19.852, pos_rot = 1 WHERE mobid = 17645809; -- Baronial_Bat @ Gustav qm1
UPDATE `mob_spawn_points` SET pos_x = 110.479, pos_y = 14.976, pos_z = 161.904, pos_rot = 1 WHERE mobid = 17649861; -- Megapod_Megalops @ Onzozo qm1
-- KettenKaefer 17490235 already at 204.052,10.25,96.414 near qm3 (200.608,11.249,99.380); leave as-is.
