-- Rafflesia family (Rafflesia, Amaranth, Belladonna, Kirtimukha and others) have four TP moves in their
-- skill lists and a Lua script for each, but the mob_skills rows are commented out in the base data, so
-- they use no TP moves. Animation, range and area follow LandSandBoat (the base file's commented-out rows
-- carry different animation ids; LandSandBoat's agree with DSP on neighbouring moves). Not seen in game.
-- Import with the map server stopped. Safe to run again (existing rows are kept).

INSERT IGNORE INTO `mob_skills` VALUES (2163,1549,'seedspray',0,11.5,2000,1500,4,0,0,0,0,0,0);
INSERT IGNORE INTO `mob_skills` VALUES (2164,1550,'viscid_emission',4,10.0,2000,1500,4,0,0,0,0,0,0);
INSERT IGNORE INTO `mob_skills` VALUES (2165,1551,'rotten_stench',1,7.0,2000,1500,4,0,0,0,0,0,0);
INSERT IGNORE INTO `mob_skills` VALUES (2166,1552,'floral_bouquet',1,10.0,2000,1500,4,0,0,0,0,0,0);

-- Bloody Caress (script: scripts/globals/mobskills/bloody_caress.lua) and its places in the Rafflesia lists.
INSERT IGNORE INTO `mob_skills` VALUES (2167,1553,'bloody_caress',0,10.0,2000,1500,4,0,0,0,0,0,0);
INSERT IGNORE INTO `mob_skill_lists` VALUES ('Rafflesia',207,2167);
INSERT IGNORE INTO `mob_skill_lists` VALUES ('Raskovnik',805,2167);
INSERT IGNORE INTO `mob_skill_lists` VALUES ('Kirtimukha',806,2167);

-- Soothing Aroma (charm; script: scripts/globals/mobskills/soothing_aroma.lua). The Raskovnik and
-- Kirtimukha lists already name 2169, only this row was missing. Id and animation 1554 are from a retail
-- capture of Raskovnik (Discord post 2021-06-26). LandSandBoat has no row for it; single target and range
-- 7 are the values of the commented-out base row and are NOT confirmed.
INSERT IGNORE INTO `mob_skills` VALUES (2169,1554,'soothing_aroma',0,7.0,2000,1500,4,0,0,0,0,0,0);
