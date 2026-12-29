-- Sunbreeze: Mumor's Encore (Qu'Bia Arena BCNM) -- SCAFFOLDING. Branch feature/sunbreeze-mumors-encore.
-- PLACEHOLDERS (flagged, not retail-verified):
--   bcnmId 534            : server-side choice, free in zone 206 (retail id is not client-visible)
--   models                : from capture 473 (Corse 0x0554, Elvaan 0x0DFA, Mumor 0x0C20)
--   mob positions         : arena area 1 of bcnm 512; run !checknav before trusting
--   family 74 (Ullegore)  : taken from Topaz, not DSP-verified
--   item 3728 flags       : Rare/Ex (49152); capture 473: 1 player obtained, other 5 statues 'do not meet the requirements...lost'
--   mob_skills            : retail ids (307, 4108-4114; the client names a move by its id); animation ids from
--                           capture 473. Ids above 4095 need the map server built with this branch.
-- Run: py -3 tools/check_sql_id_collisions.py --file <this file> --db   (from the dsp-branches tree)

-- battlefield ---------------------------------------------------------------
REPLACE INTO `bcnm_info` VALUES (534,206,'mumors_encore','',0,0,1800,99,6,181,5);
-- (bcnmId,area,mobid,condition) 1=spawned at start, 2=win requirement
DELETE FROM `bcnm_battlefield` WHERE `bcnmId` = 534;
REPLACE INTO `bcnm_battlefield` VALUES (534,1,17621560,1);
REPLACE INTO `bcnm_battlefield` VALUES (534,1,17621561,2);
-- Mumor is NOT a battlefield mob: the bcnm Lua spawns her as an ally via battlefield:insertAlly(18814) (allegiance 1)

-- loot: 6x Ullegore Statue ----------------------------------------------------
REPLACE INTO `item_basic` VALUES (3728,0,'ullegore_statue','ullegore_statue',1,49152,0,0,0);
DELETE FROM `bcnm_loot` WHERE `LootDropId` = 181;
REPLACE INTO `bcnm_loot` VALUES (181,3728,1000,1);
REPLACE INTO `bcnm_loot` VALUES (181,3728,1000,2);
REPLACE INTO `bcnm_loot` VALUES (181,3728,1000,3);
REPLACE INTO `bcnm_loot` VALUES (181,3728,1000,4);
REPLACE INTO `bcnm_loot` VALUES (181,3728,1000,5);
REPLACE INTO `bcnm_loot` VALUES (181,3728,1000,6);

-- pools 7201-7203 -------------------------------------------------------------
REPLACE INTO `mob_pools` VALUES (7201,'Ullegore_Corse','Ullegore',74,0x0000540500000000000000000000000000000000,4,5,3,240,100,0,0,0,0,0,0,32,0,537,8,0,459,0,0,9008);
REPLACE INTO `mob_pools` VALUES (7202,'Ullegore_Elvaan','Ullegore',74,0x0000FA0D00000000000000000000000000000000,4,5,3,240,100,0,0,0,0,0,0,32,0,537,8,0,460,0,0,9009);
REPLACE INTO `mob_pools` VALUES (7203,'Mumor_Encore','Mumor',149,0x0000200C00000000000000000000000000000000,19,1,3,240,100,0,0,0,0,0,0,32,0,537,8,0,461,0,0,9010);
-- groups 18812-18814: HP from capture 473 hptrack (A ~76.0k, B ~186.5k); Mumor reuses HH value
REPLACE INTO `mob_groups` VALUES (18812,7201,206,0,128,0,76000,0,99,99,0);
REPLACE INTO `mob_groups` VALUES (18813,7202,206,0,128,0,186500,0,99,99,0);
REPLACE INTO `mob_groups` VALUES (18814,7203,206,0,128,0,90000,0,99,99,1);
-- spawn points: capture 473 entity ids; coordinates are arena area 1 placeholders
REPLACE INTO `mob_spawn_points` VALUES (17621560,'Ullegore_Corse','Ullegore',18812,-400.0,-202.125,394.5,192);
REPLACE INTO `mob_spawn_points` VALUES (17621561,'Ullegore_Elvaan','Ullegore',18813,-399.989,-202.125,397.197,192);

-- mob skills: retail ids, anim ids from capture 473 --------------------------
-- valid_targets 4 = aimed at the players; a self-targeted AoE from a mob only reaches other mobs
REPLACE INTO `mob_skills` VALUES (4108,2042,'eternal_vana_illusion',0,7.0,2000,1500,4,0,0,0,0,0,0);
REPLACE INTO `mob_skills` VALUES (4113,250,'ullegores_dullness',0,7.0,2000,1500,4,64,0,0,0,0,0);
REPLACE INTO `mob_skills` VALUES (4112,253,'ullegores_smash',0,7.0,2000,1500,4,64,0,0,0,0,0);
REPLACE INTO `mob_skills` VALUES (4111,190,'hand_of_ullegore',0,7.0,2000,1500,4,64,0,0,0,0,0);
REPLACE INTO `mob_skills` VALUES (4114,149,'eternal_vana_dullness',1,25.0,2000,1500,4,64,0,0,0,0,0);
REPLACE INTO `mob_skills` VALUES (4110,2592,'shining_epilogue',1,30.0,2000,1500,1,0,0,0,0,0,0);
REPLACE INTO `mob_skills` VALUES (4109,2542,'firesday_night_fever',1,15.0,2000,1500,4,0,0,0,0,0,0);
REPLACE INTO `mob_skills` VALUES (307,439,'substitute',0,7.0,2000,1500,1,0,0,0,0,0,0);
-- skill lists (capture 473, plus Dullness on the Corse per bg-wiki): Corse = Memento Mori 530, Silence Seal 531, Envoutement 532, Dullness; Elvaan = Dullness, Smash,
-- Hand, Substitute (Vana Illusion, Vana Dullness + Shining Epilogue are script-forced); Mumor reuses HH dances 2900-2902. Flag 64 = weapon skill.
DELETE FROM `mob_skill_lists` WHERE `skill_list_id` IN (9008,9009);
REPLACE INTO `mob_skill_lists` VALUES ('Ullegore_Corse',9008,530);
REPLACE INTO `mob_skill_lists` VALUES ('Ullegore_Corse',9008,531);
REPLACE INTO `mob_skill_lists` VALUES ('Ullegore_Corse',9008,532);
REPLACE INTO `mob_skill_lists` VALUES ('Ullegore_Corse',9008,4113);
REPLACE INTO `mob_skill_lists` VALUES ('Ullegore_Elvaan',9009,4113);
REPLACE INTO `mob_skill_lists` VALUES ('Ullegore_Elvaan',9009,4112);
REPLACE INTO `mob_skill_lists` VALUES ('Ullegore_Elvaan',9009,4111);
REPLACE INTO `mob_skill_lists` VALUES ('Ullegore_Elvaan',9009,307);
REPLACE INTO `mob_skill_lists` VALUES ('Mumor_Encore',9010,2900);
REPLACE INTO `mob_skill_lists` VALUES ('Mumor_Encore',9010,2901);
REPLACE INTO `mob_skill_lists` VALUES ('Mumor_Encore',9010,2902);
REPLACE INTO `mob_skill_lists` VALUES ('Mumor_Encore',9010,4109);
-- spell lists (name,id,spell,min,max); spell ids verified in spell_list
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Corse',459,146,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Corse',459,151,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Corse',459,156,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Corse',459,161,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Corse',459,166,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Corse',459,171,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Corse',459,503,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Elvaan',460,148,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Elvaan',460,153,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Elvaan',460,158,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Elvaan',460,163,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Elvaan',460,168,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Elvaan',460,173,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Elvaan',460,219,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Ullegore_Elvaan',460,503,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Mumor_Encore',461,163,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Mumor_Encore',461,148,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Mumor_Encore',461,173,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Mumor_Encore',461,153,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Mumor_Encore',461,5,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Mumor_Encore',461,47,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Mumor_Encore',461,52,1,255);
REPLACE INTO `mob_spell_lists` VALUES ('Mumor_Encore',461,511,1,255);
