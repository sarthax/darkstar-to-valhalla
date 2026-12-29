-- Sunbreeze Curtain Call stage show, Bastok Markets (zone 235). INSTALL (run only when SUNBREEZE_2021_ADDON = 1).
-- No new ids: existing npc_list rows are moved to the 2021 capture show positions and made visible.
UPDATE npc_list SET pos_x=-245.629, pos_y=-12.00, pos_z=-68.251, pos_rot=130, status=0, look=UNHEX('0000520000000000000000000000000000000000') WHERE npcid=17740077; -- ???
UPDATE npc_list SET pos_x=-253.610, pos_y=-12.02, pos_z=-66.960, pos_rot=65, status=0 WHERE npcid=17740079; -- Uka
UPDATE npc_list SET pos_x=-253.020, pos_y=-12.02, pos_z=-71.300, pos_rot=186, status=0 WHERE npcid=17740080; -- Diva
UPDATE npc_list SET pos_x=-253.610, pos_y=-12.02, pos_z=-64.580, pos_rot=65, status=0 WHERE npcid=17740081; -- Ullegore
UPDATE npc_list SET pos_x=-252.530, pos_y=-12.02, pos_z=-65.650, pos_rot=95, status=0, look=UNHEX('0000320000000000000000000000000000000000') WHERE npcid=17740082; -- blank
UPDATE npc_list SET pos_x=-254.002, pos_y=-12.02, pos_z=-72.366, pos_rot=200, status=0 WHERE npcid=17740083; -- Foudeel
UPDATE npc_list SET pos_x=-252.805, pos_y=-12.02, pos_z=-73.066, pos_rot=200, status=0 WHERE npcid=17740085; -- Wahboud
UPDATE npc_list SET pos_x=-255.205, pos_y=-12.02, pos_z=-57.460, pos_rot=72, status=0 WHERE npcid=17740086; -- Tango
UPDATE npc_list SET pos_x=-254.002, pos_y=-12.02, pos_z=-57.190, pos_rot=72, status=0 WHERE npcid=17740087; -- Bongo
UPDATE npc_list SET pos_x=-252.805, pos_y=-12.02, pos_z=-60.810, pos_rot=72, status=0 WHERE npcid=17740088; -- Fandango
UPDATE npc_list SET pos_x=-255.205, pos_y=-12.02, pos_z=-71.666, pos_rot=200, status=0 WHERE npcid=17740089; -- Bashraf
UPDATE npc_list SET pos_x=-253.730, pos_y=-12.02, pos_z=-69.430, pos_rot=194, status=0 WHERE npcid=17740090; -- Mumor
-- Event Moogle: renamed so it does not run the Mog House Moogle script.
UPDATE npc_list SET name='Sunbreeze_Moogle', polutils_name='Moogle', status=0 WHERE npcid=17740076;
