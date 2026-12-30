-- Despoil item → status effect mapping (LSB ee1f794 sql/despoil_effects.sql)
-- Used by player:getDespoilDebuff(itemId); falls back to random despoilDebuffs pool.

DROP TABLE IF EXISTS `despoil_effects`;
CREATE TABLE `despoil_effects` (
  `itemId` smallint(5) unsigned NOT NULL,
  `effectId` smallint(5) unsigned NOT NULL,
  PRIMARY KEY (`itemId`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8;

LOCK TABLES `despoil_effects` WRITE;
INSERT INTO `despoil_effects` VALUES (644,149);   -- Mythril Ore, Defense Down
INSERT INTO `despoil_effects` VALUES (842,146);   -- Giant Bird Feather, Accuracy Down
INSERT INTO `despoil_effects` VALUES (881,149);   -- Crab Shell, Defense Down
INSERT INTO `despoil_effects` VALUES (955,167);   -- Golem Shard, Magic Defense Down
INSERT INTO `despoil_effects` VALUES (2334,175);  -- Poroggo Hat, Magic Attack Down
INSERT INTO `despoil_effects` VALUES (4376,147);  -- Meat Jerky, Attack Down
INSERT INTO `despoil_effects` VALUES (4400,13);   -- Land Crab Meat, Slow
UNLOCK TABLES;
