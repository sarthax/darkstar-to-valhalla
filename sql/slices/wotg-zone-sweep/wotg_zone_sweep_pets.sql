-- WotG [S] beastmaster pets that LandSandBoat links and DSP did not. The pets are already placed;
-- without the link a scripted pet never appears. Take effect after a map server restart.

DELETE FROM `mob_pets` WHERE mob_mobid IN (17117250, 17166431, 17166484, 17166488, 17166579, 17170499);

INSERT INTO `mob_pets` VALUES (17117250, 1, 9); -- Vunkerl Inlet [S]: Pallas -> Pallas's Tiger
INSERT INTO `mob_pets` VALUES (17166431, 1, 9); -- West Sarutabaruta [S]: Goblin Patrolman -> Goblin's Rarab
INSERT INTO `mob_pets` VALUES (17166484, 1, 9); -- West Sarutabaruta [S]: Goblin Patrolman -> Goblin's Rarab
INSERT INTO `mob_pets` VALUES (17166488, 1, 9); -- West Sarutabaruta [S]: Goblin Patrolman -> Goblin's Rarab
INSERT INTO `mob_pets` VALUES (17166579, 1, 9); -- West Sarutabaruta [S]: Goblin Patrolman -> Goblin's Rarab
INSERT INTO `mob_pets` VALUES (17170499, 1, 9); -- Fort Karugo-Narugo [S]: Kirtimukha -> Death Jacket
