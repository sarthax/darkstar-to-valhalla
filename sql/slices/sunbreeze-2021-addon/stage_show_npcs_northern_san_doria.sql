-- Sunbreeze Curtain Call stage show, Northern San d'Oria (zone 231). INSTALL (run only when SUNBREEZE_2021_ADDON = 1).
-- No new ids: existing npc_list rows are moved to the 2021 capture show positions and made visible.
UPDATE npc_list SET pos_x=-229.224, pos_y=8.0, pos_z=70.915, pos_rot=130, status=0 WHERE npcid=17723754; -- ???
UPDATE npc_list SET pos_x=-239.295, pos_y=8.0, pos_z=71.066, pos_rot=0, status=0 WHERE npcid=17723755; -- Mumor
UPDATE npc_list SET pos_x=-236.125, pos_y=8.0, pos_z=73.516, pos_rot=95, status=0 WHERE npcid=17723756; -- Uka
UPDATE npc_list SET pos_x=-236.615, pos_y=8.0, pos_z=67.866, pos_rot=200, status=0 WHERE npcid=17723757; -- Diva
UPDATE npc_list SET pos_x=-237.205, pos_y=8.0, pos_z=74.586, pos_rot=72, status=0 WHERE npcid=17723758; -- Ullegore
UPDATE npc_list SET pos_x=-236.125, pos_y=8.0, pos_z=73.516, pos_rot=95, status=0 WHERE npcid=17723759; -- blank
UPDATE npc_list SET pos_x=-237.597, pos_y=8.0, pos_z=66.800, pos_rot=200, status=0 WHERE npcid=17723760; -- Foudeel
UPDATE npc_list SET pos_x=-238.800, pos_y=8.0, pos_z=67.500, pos_rot=200, status=0 WHERE npcid=17723761; -- Bashraf
UPDATE npc_list SET pos_x=-236.400, pos_y=8.0, pos_z=66.100, pos_rot=200, status=0 WHERE npcid=17723762; -- Wahboud
UPDATE npc_list SET pos_x=-238.800, pos_y=8.0, pos_z=81.706, pos_rot=72, status=0 WHERE npcid=17723763; -- Tango
UPDATE npc_list SET pos_x=-237.597, pos_y=8.0, pos_z=81.976, pos_rot=72, status=0 WHERE npcid=17723764; -- Bongo
UPDATE npc_list SET pos_x=-236.400, pos_y=8.0, pos_z=78.356, pos_rot=72, status=0 WHERE npcid=17723765; -- Fandango
-- Event Moogle: renamed so it does not run the Mog House Moogle script.
UPDATE npc_list SET name='Sunbreeze_Moogle', polutils_name='Moogle', status=0 WHERE npcid=17723753;
