/*
MySQL Data Transfer
Source Host: localhost
Source Database: dspdb
Target Host: localhost
Target Database: dspdb
Date: 31/08/2012 18:09:30
*/

SET FOREIGN_KEY_CHECKS=0;
-- ----------------------------
-- Table structure for bcnm_loot
-- ----------------------------
DROP TABLE IF EXISTS `bcnm_loot`;
CREATE TABLE `bcnm_loot` (
  `LootDropId` smallint(5) unsigned NOT NULL default '0',
  `itemId` smallint(5) unsigned NOT NULL default '0',
  `rolls` smallint(5) unsigned NOT NULL default '0',
  `lootGroupId` tinyint(3) unsigned NOT NULL default '0',
  KEY `LootDropId` (`LootDropId`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8 AVG_ROW_LENGTH=9;

-- ----------------------------
-- Records 
-- ----------------------------
INSERT INTO `bcnm_loot` VALUES ('100', '13292', '75', '0'); -- Guardian's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13287', '32', '0'); -- Kampfer Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13300', '54', '0'); -- Conjurer's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13298', '32', '0'); -- Shinobi Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13293', '97', '0'); -- Slayer's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13289', '75', '0'); -- Sorcerer's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13286', '108', '0'); -- Soldier's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13294', '22', '0'); -- Tamer's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13296', '65', '0'); -- Tracker's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13299', '32', '0'); -- Drake Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13290', '32', '0'); -- Fencer's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13295', '86', '0'); -- Minstrel's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13288', '86', '0'); -- Medicine Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13291', '75', '0'); -- Rogue's Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13297', '11', '0'); -- Ronin Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13447', '32', '0'); -- Platinum Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13548', '376', '1'); -- Astral Ring
INSERT INTO `bcnm_loot` VALUES ('100', '13447', '22', '1'); -- Platinum Ring
INSERT INTO `bcnm_loot` VALUES ('100', '4818', '65', '1'); -- Scroll of Quake
INSERT INTO `bcnm_loot` VALUES ('100', '859', '0', '1'); -- Ram Skin, 0% according to wiki
INSERT INTO `bcnm_loot` VALUES ('100', '4172', '11', '1'); -- Reraiser
INSERT INTO `bcnm_loot` VALUES ('100', '653', '22', '1'); -- Mythril Ingot
INSERT INTO `bcnm_loot` VALUES ('100', '4902', '0', '1'); -- Light Spirit Pact, 0% according to wiki
INSERT INTO `bcnm_loot` VALUES ('100', '4814', '32', '1'); -- Scroll of Freeze
INSERT INTO `bcnm_loot` VALUES ('100', '4719', '43', '1'); -- Scroll of Regen III
INSERT INTO `bcnm_loot` VALUES ('100', '4621', '32', '1'); -- Scroll of Raise II
INSERT INTO `bcnm_loot` VALUES ('100', '703', '11', '1'); -- Petrified Log
INSERT INTO `bcnm_loot` VALUES ('100', '887', '11', '1'); -- Coral Fragment
INSERT INTO `bcnm_loot` VALUES ('100', '700', '11', '1'); -- Mahogany Log
INSERT INTO `bcnm_loot` VALUES ('100', '738', '43', '1'); -- Platinum Ore
INSERT INTO `bcnm_loot` VALUES ('100', '737', '108', '1'); -- Gold Ore
INSERT INTO `bcnm_loot` VALUES ('100', '645', '32', '1'); -- Darksteel Ore
INSERT INTO `bcnm_loot` VALUES ('100', '644', '65', '1'); -- Mythril Ore
INSERT INTO `bcnm_loot` VALUES ('100', '745', '0', '1'); -- Gold Ingot, 0% according to wiki 
INSERT INTO `bcnm_loot` VALUES ('100', '654', '11', '1'); -- Darksteel Ingot
INSERT INTO `bcnm_loot` VALUES ('100', '746', '11', '1'); -- Platinum Ingot
INSERT INTO `bcnm_loot` VALUES ('100', '702', '11', '1'); -- Ebony Log
INSERT INTO `bcnm_loot` VALUES ('100', '895', '11', '1'); -- Ram Horn
INSERT INTO `bcnm_loot` VALUES ('100', '902', '11', '1'); -- Demon Horn
INSERT INTO `bcnm_loot` VALUES ('100', '1116', '0', '1'); -- Manticore Hide, 0% according to wiki
INSERT INTO `bcnm_loot` VALUES ('100', '1122', '11', '1'); -- Wyvern Skin
INSERT INTO `bcnm_loot` VALUES ('100', '866', '11', '1'); -- Wyvern Scales
INSERT INTO `bcnm_loot` VALUES ('73', '4570', '1000', '0'); -- Bird Egg
INSERT INTO `bcnm_loot` VALUES ('73', '14735', '125', '1'); -- Ashigaru Earring
INSERT INTO `bcnm_loot` VALUES ('73', '14732', '125', '1'); -- Trimmer's Earring
INSERT INTO `bcnm_loot` VALUES ('73', '14734', '125', '1'); -- Beater's Earring
INSERT INTO `bcnm_loot` VALUES ('73', '13437', '125', '1'); -- Healer's Earring
INSERT INTO `bcnm_loot` VALUES ('73', '13435', '125', '1'); -- Mercenary's Earring
INSERT INTO `bcnm_loot` VALUES ('73', '14733', '125', '1'); -- Singer's Earring
INSERT INTO `bcnm_loot` VALUES ('73', '13438', '125', '1'); -- Wizard's Earring
INSERT INTO `bcnm_loot` VALUES ('73', '13436', '125', '1'); -- Wrestler's Earring
INSERT INTO `bcnm_loot` VALUES ('73', '15285', '142', '2'); -- Avatar Belt
INSERT INTO `bcnm_loot` VALUES ('73', '15276', '142', '2'); -- Dagger Belt
INSERT INTO `bcnm_loot` VALUES ('73', '15284', '142', '2'); -- Lance Belt
INSERT INTO `bcnm_loot` VALUES ('73', '15275', '142', '2'); -- Rapier Belt
INSERT INTO `bcnm_loot` VALUES ('73', '15283', '142', '2'); -- Sarashi
INSERT INTO `bcnm_loot` VALUES ('73', '15278', '142', '2'); -- Scythe Belt
INSERT INTO `bcnm_loot` VALUES ('73', '15277', '142', '2'); -- Shield Belt
INSERT INTO `bcnm_loot` VALUES ('73', '4868', '105', '3'); -- Scroll of Dispel
INSERT INTO `bcnm_loot` VALUES ('73', '4751', '79', '3'); -- Scroll of Erase
INSERT INTO `bcnm_loot` VALUES ('73', '5070', '421', '3'); -- Scroll of Magic Finale
INSERT INTO `bcnm_loot` VALUES ('73', '4947', '79', '3'); -- Scroll of Utsusemi: Ni
INSERT INTO `bcnm_loot` VALUES ('73', '847', '330', '4'); -- Bird Feather
INSERT INTO `bcnm_loot` VALUES ('73', '694', '130', '4'); -- Chestnut Log
INSERT INTO `bcnm_loot` VALUES ('73', '690', '125', '4'); -- Elm Log
INSERT INTO `bcnm_loot` VALUES ('73', '4132', '210', '4'); -- Hi-Ether
INSERT INTO `bcnm_loot` VALUES ('73', '4222', '235', '4'); -- Horn Quiver
INSERT INTO `bcnm_loot` VALUES ('73', '651', '98', '4'); -- Iron Ingot
INSERT INTO `bcnm_loot` VALUES ('73', '795', '130', '4'); -- Lapis Lazuli
INSERT INTO `bcnm_loot` VALUES ('73', '796', '150', '4'); -- Light Opal
INSERT INTO `bcnm_loot` VALUES ('73', '653', '184', '4'); -- Mythril Ingot
INSERT INTO `bcnm_loot` VALUES ('73', '644', '159', '4'); -- Mythril Ore
INSERT INTO `bcnm_loot` VALUES ('73', '799', '160', '4'); -- Onyx
INSERT INTO `bcnm_loot` VALUES ('73', '736', '180', '4'); -- Silver Ore
INSERT INTO `bcnm_loot` VALUES ('73', '744', '175', '4'); -- Silver Ingot
INSERT INTO `bcnm_loot` VALUES ('76', '18047', '188', '0');
INSERT INTO `bcnm_loot` VALUES ('76', '17939', '27', '0');
INSERT INTO `bcnm_loot` VALUES ('76', '17937', '170', '0');
INSERT INTO `bcnm_loot` VALUES ('76', '1441', '295', '0');
INSERT INTO `bcnm_loot` VALUES ('76', '18351', '27', '0');
INSERT INTO `bcnm_loot` VALUES ('76', '17464', '71', '0');
INSERT INTO `bcnm_loot` VALUES ('76', '17575', '196', '0');
INSERT INTO `bcnm_loot` VALUES ('76', '18211', '45', '1');
INSERT INTO `bcnm_loot` VALUES ('76', '17576', '259', '1');
INSERT INTO `bcnm_loot` VALUES ('76', '17245', '241', '1');
INSERT INTO `bcnm_loot` VALUES ('76', '17838', '143', '1');
INSERT INTO `bcnm_loot` VALUES ('76', '1442', '161', '1');
INSERT INTO `bcnm_loot` VALUES ('76', '17996', '143', '1');
INSERT INTO `bcnm_loot` VALUES ('76', '17578', '36', '1');
INSERT INTO `bcnm_loot` VALUES ('76', '683', '446', '2');
INSERT INTO `bcnm_loot` VALUES ('76', '908', '420', '2');
INSERT INTO `bcnm_loot` VALUES ('76', '1312', '71', '2');
INSERT INTO `bcnm_loot` VALUES ('76', '14080', '26', '2');
INSERT INTO `bcnm_loot` VALUES ('76', '887', '116', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '645', '89', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '902', '71', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '702', '152', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '737', '107', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '823', '89', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '1465', '45', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '4173', '71', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '700', '107', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '703', '223', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '738', '116', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '830', '54', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '895', '54', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '1132', '71', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '4172', '45', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '866', '54', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '4174', '63', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '4175', '45', '3');
INSERT INTO `bcnm_loot` VALUES ('76', '683', '268', '4');
INSERT INTO `bcnm_loot` VALUES ('76', '1525', '143', '4');
INSERT INTO `bcnm_loot` VALUES ('76', '4205', '80', '4');
INSERT INTO `bcnm_loot` VALUES ('76', '4201', '143', '4');
INSERT INTO `bcnm_loot` VALUES ('76', '4199', '214', '4');
INSERT INTO `bcnm_loot` VALUES ('76', '4203', '196', '4');
INSERT INTO `bcnm_loot` VALUES ('76', '646', '107', '5');
INSERT INTO `bcnm_loot` VALUES ('76', '4211', '89', '5');
INSERT INTO `bcnm_loot` VALUES ('76', '645', '179', '5');
INSERT INTO `bcnm_loot` VALUES ('76', '4213', '134', '5');
INSERT INTO `bcnm_loot` VALUES ('76', '4207', '152', '5');
INSERT INTO `bcnm_loot` VALUES ('76', '4209', '80', '5');
INSERT INTO `bcnm_loot` VALUES ('76', '739', '80', '5');
INSERT INTO `bcnm_loot` VALUES ('76', '738', '107', '5');
INSERT INTO `bcnm_loot` VALUES ('76', '17698', '152', '5');
INSERT INTO `bcnm_loot` VALUES ('76', '4135', '295', '6');
INSERT INTO `bcnm_loot` VALUES ('76', '4119', '250', '6');
INSERT INTO `bcnm_loot` VALUES ('76', '4173', '196', '6');
INSERT INTO `bcnm_loot` VALUES ('76', '4175', '214', '6');
INSERT INTO `bcnm_loot` VALUES ('76', '887', '139', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '645', '59', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '902', '50', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '702', '109', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '737', '69', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '1465', '99', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '4173', '79', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '700', '129', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '644', '119', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '844', '69', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '703', '168', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '738', '129', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '895', '109', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '1132', '79', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '4174', '69', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '866', '79', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '4172', '50', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '823', '89', '7');
INSERT INTO `bcnm_loot` VALUES ('76', '1110', '109', '8');
INSERT INTO `bcnm_loot` VALUES ('76', '836', '89', '8');
INSERT INTO `bcnm_loot` VALUES ('76', '658', '78', '8');
INSERT INTO `bcnm_loot` VALUES ('76', '837', '99', '8');
INSERT INTO `bcnm_loot` VALUES ('76', '942', '188', '8');
INSERT INTO `bcnm_loot` VALUES ('76', '844', '238', '8');
INSERT INTO `bcnm_loot` VALUES ('76', '1132', '109', '8');
INSERT INTO `bcnm_loot` VALUES ('76', '722', '79', '9');
INSERT INTO `bcnm_loot` VALUES ('76', '1446', '257', '9');
INSERT INTO `bcnm_loot` VALUES ('76', '703', '337', '9');
INSERT INTO `bcnm_loot` VALUES ('76', '831', '149', '9');
INSERT INTO `bcnm_loot` VALUES ('76', '3343', '1', '10');
INSERT INTO `bcnm_loot` VALUES ('105', '1603', '100', '0');
INSERT INTO `bcnm_loot` VALUES ('105', '915', '250', '1');
INSERT INTO `bcnm_loot` VALUES ('105', '4112', '300', '1');
INSERT INTO `bcnm_loot` VALUES ('105', '4113', '180', '1');
INSERT INTO `bcnm_loot` VALUES ('105', '4898', '130', '1');
INSERT INTO `bcnm_loot` VALUES ('105', '825', '280', '1');
INSERT INTO `bcnm_loot` VALUES ('105', '749', '250', '2');
INSERT INTO `bcnm_loot` VALUES ('105', '17786', '190', '2');
INSERT INTO `bcnm_loot` VALUES ('105', '827', '270', '2');
INSERT INTO `bcnm_loot` VALUES ('105', '18171', '145', '2');
INSERT INTO `bcnm_loot` VALUES ('105', '824', '295', '2');
INSERT INTO `bcnm_loot` VALUES ('105', '826', '260', '2');
INSERT INTO `bcnm_loot` VALUES ('105', '18209', '100', '3');
INSERT INTO `bcnm_loot` VALUES ('105', '0', '100', '3');
INSERT INTO `bcnm_loot` VALUES ('105', '924', '100', '4');
INSERT INTO `bcnm_loot` VALUES ('105', '924', '100', '5');
INSERT INTO `bcnm_loot` VALUES ('105', '18170', '235', '6');
INSERT INTO `bcnm_loot` VALUES ('105', '17271', '235', '6');
INSERT INTO `bcnm_loot` VALUES ('105', '17692', '235', '6');
INSERT INTO `bcnm_loot` VALUES ('105', '17571', '235', '6');
INSERT INTO `bcnm_loot` VALUES ('105', '17820', '255', '6');
INSERT INTO `bcnm_loot` VALUES ('105', '1601', '260', '6');
INSERT INTO `bcnm_loot` VALUES ('105', '4853', '250', '6');
INSERT INTO `bcnm_loot` VALUES ('105', '930', '190', '6');
INSERT INTO `bcnm_loot` VALUES ('81', '1473', '813', '0');
INSERT INTO `bcnm_loot` VALUES ('81', '13552', '55', '0');
INSERT INTO `bcnm_loot` VALUES ('81', '901', '123', '0');
INSERT INTO `bcnm_loot` VALUES ('81', '17207', '216', '1');
INSERT INTO `bcnm_loot` VALUES ('81', '18005', '295', '1');
INSERT INTO `bcnm_loot` VALUES ('81', '18217', '239', '1');
INSERT INTO `bcnm_loot` VALUES ('81', '17793', '231', '1');
INSERT INTO `bcnm_loot` VALUES ('81', '17624', '504', '2');
INSERT INTO `bcnm_loot` VALUES ('81', '655', '4', '2');
INSERT INTO `bcnm_loot` VALUES ('81', '19027', '86', '2');
INSERT INTO `bcnm_loot` VALUES ('81', '747', '22', '2');
INSERT INTO `bcnm_loot` VALUES ('81', '19025', '146', '2');
INSERT INTO `bcnm_loot` VALUES ('81', '19024', '22', '2');
INSERT INTO `bcnm_loot` VALUES ('81', '15295', '287', '3');
INSERT INTO `bcnm_loot` VALUES ('81', '12407', '216', '3');
INSERT INTO `bcnm_loot` VALUES ('81', '14871', '198', '3');
INSERT INTO `bcnm_loot` VALUES ('81', '15294', '287', '3');
INSERT INTO `bcnm_loot` VALUES ('81', '887', '52', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '645', '56', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '902', '41', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '702', '63', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '737', '52', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '823', '26', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '1465', '11', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '4173', '37', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '700', '101', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '653', '0', '4'); -- this is "zero" on ffxiclopedia???
INSERT INTO `bcnm_loot` VALUES ('81', '644', '52', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '703', '116', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '844', '15', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '942', '56', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '738', '45', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '830', '22', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '895', '67', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '1132', '119', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '4172', '45', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '4174', '19', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '4175', '41', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '866', '34', '4');
INSERT INTO `bcnm_loot` VALUES ('81', '1110', '78', '5');
INSERT INTO `bcnm_loot` VALUES ('81', '836', '56', '5');
INSERT INTO `bcnm_loot` VALUES ('81', '658', '93', '5');
INSERT INTO `bcnm_loot` VALUES ('81', '837', '56', '5');
INSERT INTO `bcnm_loot` VALUES ('81', '942', '157', '5');
INSERT INTO `bcnm_loot` VALUES ('81', '844', '276', '5');
INSERT INTO `bcnm_loot` VALUES ('81', '1132', '209', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '843', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('82', '17827', '217', '1');
INSERT INTO `bcnm_loot` VALUES ('82', '17699', '174', '1');
INSERT INTO `bcnm_loot` VALUES ('82', '17275', '333', '1');
INSERT INTO `bcnm_loot` VALUES ('82', '18053', '174', '1');
INSERT INTO `bcnm_loot` VALUES ('82', '19027', '144', '2');
INSERT INTO `bcnm_loot` VALUES ('82', '658', '275', '2');
INSERT INTO `bcnm_loot` VALUES ('82', '843', '275', '2');       
INSERT INTO `bcnm_loot` VALUES ('82', '19025', '203', '2');
INSERT INTO `bcnm_loot` VALUES ('82', '19026', '116', '2');
INSERT INTO `bcnm_loot` VALUES ('82', '655', '159', '3');
INSERT INTO `bcnm_loot` VALUES ('82', '747', '290', '3');
INSERT INTO `bcnm_loot` VALUES ('82', '14765', '406', '3');
INSERT INTO `bcnm_loot` VALUES ('82', '15325', '159', '4');
INSERT INTO `bcnm_loot` VALUES ('82', '14872', '217', '4');
INSERT INTO `bcnm_loot` VALUES ('82', '15181', '145', '4');
INSERT INTO `bcnm_loot` VALUES ('82', '15387', '159', '4');
INSERT INTO `bcnm_loot` VALUES ('82', '887', '101', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '645', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '902', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '702', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '737', '101', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '823', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '1465', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '700', '43', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '644', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '703', '58', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '738', '14', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '830', '58', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '895', '14', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '4174', '58', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '4175', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '837', '72', '5');
INSERT INTO `bcnm_loot` VALUES ('82', '1110', '87', '6');
INSERT INTO `bcnm_loot` VALUES ('82', '658', '14', '6');
INSERT INTO `bcnm_loot` VALUES ('82', '836', '29', '6');
INSERT INTO `bcnm_loot` VALUES ('82', '942', '174', '6');
INSERT INTO `bcnm_loot` VALUES ('82', '844', '246', '6');
INSERT INTO `bcnm_loot` VALUES ('82', '1132', '159', '6');
INSERT INTO `bcnm_loot` VALUES ('34', '891', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('34', '4900', '306', '1');
INSERT INTO `bcnm_loot` VALUES ('34', '4744', '319', '1');
INSERT INTO `bcnm_loot` VALUES ('34', '4745', '125', '1');
INSERT INTO `bcnm_loot` VALUES ('34', '4746', '222', '1');
INSERT INTO `bcnm_loot` VALUES ('34', '17786', '153', '2');
INSERT INTO `bcnm_loot` VALUES ('34', '18170', '139', '2');
INSERT INTO `bcnm_loot` VALUES ('34', '16687', '83', '2');
INSERT INTO `bcnm_loot` VALUES ('34', '17571', '97', '2');
INSERT INTO `bcnm_loot` VALUES ('34', '17993', '125', '2');
INSERT INTO `bcnm_loot` VALUES ('34', '749', '444', '2');
INSERT INTO `bcnm_loot` VALUES ('34', '773', '56', '2');
INSERT INTO `bcnm_loot` VALUES ('34', '17820', '111', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '17993', '139', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '18170', '139', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '18085', '42', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '16959', '181', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '774', '97', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '769', '69', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '776', '14', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '775', '28', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '772', '28', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '771', '14', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '770', '69', '3');
INSERT INTO `bcnm_loot` VALUES ('34', '13548', '167', '4');
INSERT INTO `bcnm_loot` VALUES ('34', '922', '444', '4');
INSERT INTO `bcnm_loot` VALUES ('34', '0', '600', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '3339', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('107', '1441', '312', '1');
INSERT INTO `bcnm_loot` VALUES ('107', '17694', '182', '1');
INSERT INTO `bcnm_loot` VALUES ('107', '18047', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('107', '17937', '43', '1');
INSERT INTO `bcnm_loot` VALUES ('107', '18173', '181', '1');
INSERT INTO `bcnm_loot` VALUES ('107', '17823', '217', '1');
INSERT INTO `bcnm_loot` VALUES ('107', '17575', '43', '1');
INSERT INTO `bcnm_loot` VALUES ('107', '1442', '159', '2');
INSERT INTO `bcnm_loot` VALUES ('107', '17695', '151', '2');
INSERT INTO `bcnm_loot` VALUES ('107', '18088', '167', '2');
INSERT INTO `bcnm_loot` VALUES ('107', '17576', '95', '2');
INSERT INTO `bcnm_loot` VALUES ('107', '17245', '95', '2');
INSERT INTO `bcnm_loot` VALUES ('107', '17996', '56', '2');
INSERT INTO `bcnm_loot` VALUES ('107', '17789', '341', '2');
INSERT INTO `bcnm_loot` VALUES ('107', '4486', '522', '3');
INSERT INTO `bcnm_loot` VALUES ('107', '4272', '346', '3');
INSERT INTO `bcnm_loot` VALUES ('107', '17928', '82', '3');
INSERT INTO `bcnm_loot` VALUES ('107', '13189', '59', '3');
INSERT INTO `bcnm_loot` VALUES ('107', '887', '32', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '645', '71', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '902', '79', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '702', '56', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '737', '71', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '823', '32', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '4173', '48', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '700', '127', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '644', '111', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '703', '183', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '942', '40', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '738', '56', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '895', '24', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '1132', '119', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '4172', '56', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '4175', '40', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '866', '24', '4');
INSERT INTO `bcnm_loot` VALUES ('107', '1526', '210', '5');
INSERT INTO `bcnm_loot` VALUES ('107', '1313', '775', '5');
INSERT INTO `bcnm_loot` VALUES ('107', '4209', '94', '6');
INSERT INTO `bcnm_loot` VALUES ('107', '4207', '130', '6');
INSERT INTO `bcnm_loot` VALUES ('107', '4211', '116', '6');
INSERT INTO `bcnm_loot` VALUES ('107', '4213', '51', '6');
INSERT INTO `bcnm_loot` VALUES ('107', '1132', '246', '6');
INSERT INTO `bcnm_loot` VALUES ('107', '17582', '246', '6');
INSERT INTO `bcnm_loot` VALUES ('107', '4135', '290', '7');
INSERT INTO `bcnm_loot` VALUES ('107', '4119', '225', '7');
INSERT INTO `bcnm_loot` VALUES ('107', '4173', '210', '7');
INSERT INTO `bcnm_loot` VALUES ('107', '4175', '217', '7');
INSERT INTO `bcnm_loot` VALUES ('107', '887', '87', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '645', '80', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '902', '58', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '702', '72', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '737', '87', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '823', '14', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '4173', '22', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '700', '80', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '644', '36', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '703', '145', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '844', '7', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '738', '51', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '830', '29', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '895', '36', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '1132', '72', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '4172', '29', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '4174', '29', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '4175', '7', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '866', '22', '8');
INSERT INTO `bcnm_loot` VALUES ('107', '1110', '58', '9');
INSERT INTO `bcnm_loot` VALUES ('107', '836', '36', '9');
INSERT INTO `bcnm_loot` VALUES ('107', '658', '72', '9');
INSERT INTO `bcnm_loot` VALUES ('107', '837', '22', '9');
INSERT INTO `bcnm_loot` VALUES ('107', '942', '275', '9');
INSERT INTO `bcnm_loot` VALUES ('107', '844', '196', '9');
INSERT INTO `bcnm_loot` VALUES ('107', '1132', '225', '9');
INSERT INTO `bcnm_loot` VALUES ('107', '722', '94', '10');
INSERT INTO `bcnm_loot` VALUES ('107', '1446', '196', '10');
INSERT INTO `bcnm_loot` VALUES ('107', '703', '572', '10');
INSERT INTO `bcnm_loot` VALUES ('107', '831', '43', '10');
INSERT INTO `bcnm_loot` VALUES ('10', '13153', '250', '0');
INSERT INTO `bcnm_loot` VALUES ('10', '13156', '250', '0');
INSERT INTO `bcnm_loot` VALUES ('10', '13157', '250', '0');
INSERT INTO `bcnm_loot` VALUES ('10', '13161', '250', '0');
INSERT INTO `bcnm_loot` VALUES ('10', '751', '258', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '4874', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '4751', '143', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '4714', '119', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '4896', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '1255', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '1256', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '1257', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '1258', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '1259', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '1260', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '1261', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '1262', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('10', '751', '833', '2');
INSERT INTO `bcnm_loot` VALUES ('10', '1256', '169', '2');
INSERT INTO `bcnm_loot` VALUES ('10', '13155', '250', '3');
INSERT INTO `bcnm_loot` VALUES ('10', '13148', '250', '3');
INSERT INTO `bcnm_loot` VALUES ('10', '13151', '250', '3');
INSERT INTO `bcnm_loot` VALUES ('10', '13158', '250', '3');
INSERT INTO `bcnm_loot` VALUES ('10', '654', '154', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '797', '154', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '745', '154', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '791', '77', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '4175', '77', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '653', '153', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '801', '30', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '802', '30', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '803', '30', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '805', '30', '4'); -- lots of unknown groupings in group 4
INSERT INTO `bcnm_loot` VALUES ('10', '791', '30', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '702', '30', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '700', '30', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '942', '30', '4');
INSERT INTO `bcnm_loot` VALUES ('10', '654', '77', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '802', '134', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '652', '154', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '801', '50', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '4173', '154', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '784', '121', '5'); -- lots of unknown groupings in group 5
INSERT INTO `bcnm_loot` VALUES ('10', '837', '10', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '1110', '10', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '769', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '770', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '771', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '772', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '773', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '774', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '775', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '776', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('10', '810', '50', '5');
INSERT INTO `bcnm_loot` VALUES ('11', '1441', '169', '0');
INSERT INTO `bcnm_loot` VALUES ('11', '17939', '268', '0');
INSERT INTO `bcnm_loot` VALUES ('11', '17823', '99', '0');
INSERT INTO `bcnm_loot` VALUES ('11', '18173', '85', '0');
INSERT INTO `bcnm_loot` VALUES ('11', '17694', '70', '0');
INSERT INTO `bcnm_loot` VALUES ('11', '17464', '85', '0');
INSERT INTO `bcnm_loot` VALUES ('11', '18351', '225', '0');
INSERT INTO `bcnm_loot` VALUES ('11', '1442', '169', '1');
INSERT INTO `bcnm_loot` VALUES ('11', '17789', '14', '1');
INSERT INTO `bcnm_loot` VALUES ('11', '17838', '239', '1');
INSERT INTO `bcnm_loot` VALUES ('11', '18088', '85', '1');
INSERT INTO `bcnm_loot` VALUES ('11', '18211', '254', '1');
INSERT INTO `bcnm_loot` VALUES ('11', '17578', '183', '1');
INSERT INTO `bcnm_loot` VALUES ('11', '17695', '70', '1');
INSERT INTO `bcnm_loot` VALUES ('11', '860', '535', '2');
INSERT INTO `bcnm_loot` VALUES ('11', '883', '366', '2');
INSERT INTO `bcnm_loot` VALUES ('11', '17108', '48', '2');
INSERT INTO `bcnm_loot` VALUES ('11', '902', '99', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '703', '70', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '1132', '70', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '830', '28', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '4173', '113', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '703', '211', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '942', '141', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '737', '56', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '644', '85', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '887', '70', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '700', '85', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '866', '42', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '645', '42', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '895', '70', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '702', '85', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '4172', '28', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '738', '42', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '4174', '42', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '4175', '7', '3');
INSERT INTO `bcnm_loot` VALUES ('11', '1527', '208', '4');
INSERT INTO `bcnm_loot` VALUES ('11', '883', '296', '4');
INSERT INTO `bcnm_loot` VALUES ('11', '4199', '155', '4');
INSERT INTO `bcnm_loot` VALUES ('11', '4201', '70', '4');
INSERT INTO `bcnm_loot` VALUES ('11', '4205', '141', '4');
INSERT INTO `bcnm_loot` VALUES ('11', '4203', '113', '4');
INSERT INTO `bcnm_loot` VALUES ('11', '3341', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('11', '4209', '169', '6');
INSERT INTO `bcnm_loot` VALUES ('11', '4207', '70', '6');
INSERT INTO `bcnm_loot` VALUES ('11', '4211', '113', '6');
INSERT INTO `bcnm_loot` VALUES ('11', '4213', '155', '6');
INSERT INTO `bcnm_loot` VALUES ('11', '17840', '254', '6');
INSERT INTO `bcnm_loot` VALUES ('11', '785', '99', '6');
INSERT INTO `bcnm_loot` VALUES ('11', '804', '42', '6');
INSERT INTO `bcnm_loot` VALUES ('11', '786', '56', '6');
INSERT INTO `bcnm_loot` VALUES ('11', '787', '28', '6');
INSERT INTO `bcnm_loot` VALUES ('11', '4135', '296', '7');
INSERT INTO `bcnm_loot` VALUES ('11', '4119', '225', '7');
INSERT INTO `bcnm_loot` VALUES ('11', '4173', '197', '7');
INSERT INTO `bcnm_loot` VALUES ('11', '4175', '282', '7');
INSERT INTO `bcnm_loot` VALUES ('11', '887', '141', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '1132', '14', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '902', '113', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '737', '28', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '644', '85', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '4174', '56', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '895', '28', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '703', '296', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '738', '14', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '700', '56', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '866', '70', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '1465', '42', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '645', '42', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '702', '42', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '4173', '42', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '823', '113', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '830', '28', '8');
INSERT INTO `bcnm_loot` VALUES ('11', '1132', '127', '9');
INSERT INTO `bcnm_loot` VALUES ('11', '837', '56', '9');
INSERT INTO `bcnm_loot` VALUES ('11', '942', '225', '9');
INSERT INTO `bcnm_loot` VALUES ('11', '844', '423', '9');
INSERT INTO `bcnm_loot` VALUES ('11', '836', '70', '9');
INSERT INTO `bcnm_loot` VALUES ('11', '658', '42', '9');
INSERT INTO `bcnm_loot` VALUES ('11', '1110', '85', '9');
INSERT INTO `bcnm_loot` VALUES ('11', '703', '563', '10');
INSERT INTO `bcnm_loot` VALUES ('11', '1446', '296', '10');
INSERT INTO `bcnm_loot` VALUES ('11', '831', '14', '10');
INSERT INTO `bcnm_loot` VALUES ('11', '722', '141', '10');
INSERT INTO `bcnm_loot` VALUES ('12', '846', '1000', '0'); -- LootID 12 needs 100% chance to drop 4k gil
INSERT INTO `bcnm_loot` VALUES ('12', '1601', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('12', '12486', '364', '2');
INSERT INTO `bcnm_loot` VALUES ('12', '846', '636', '2'); -- Temp fix for Chance to get zero items (This item doesnt drop here)  ~63.6%
INSERT INTO `bcnm_loot` VALUES ('12', '12400', '175', '3');
INSERT INTO `bcnm_loot` VALUES ('12', '12399', '175', '3');
INSERT INTO `bcnm_loot` VALUES ('12', '12395', '175', '3');
INSERT INTO `bcnm_loot` VALUES ('12', '12390', '175', '3');
INSERT INTO `bcnm_loot` VALUES ('12', '809', '100', '3');
INSERT INTO `bcnm_loot` VALUES ('12', '795', '100', '3');
INSERT INTO `bcnm_loot` VALUES ('12', '796', '100', '3');
INSERT INTO `bcnm_loot` VALUES ('12', '13659', '250', '4');
INSERT INTO `bcnm_loot` VALUES ('12', '13668', '250', '4');
INSERT INTO `bcnm_loot` VALUES ('12', '13662', '250', '4');
INSERT INTO `bcnm_loot` VALUES ('12', '13672', '250', '4');
INSERT INTO `bcnm_loot` VALUES ('12', '4947', '70', '5');
INSERT INTO `bcnm_loot` VALUES ('12', '5070', '70', '5');
INSERT INTO `bcnm_loot` VALUES ('12', '17863', '150', '5');
INSERT INTO `bcnm_loot` VALUES ('12', '799', '100', '5');
INSERT INTO `bcnm_loot` VALUES ('12', '795', '100', '5');
INSERT INTO `bcnm_loot` VALUES ('12', '796', '100', '5');
INSERT INTO `bcnm_loot` VALUES ('12', '4868', '150', '5'); -- putting all 4 unkown groups in this collumn
INSERT INTO `bcnm_loot` VALUES ('12', '4751', '100', '5');
INSERT INTO `bcnm_loot` VALUES ('12', '690', '90', '5');
INSERT INTO `bcnm_loot` VALUES ('12', '1602', '70', '5');
INSERT INTO `bcnm_loot` VALUES ('14', '939', '50', '0'); --  Temp fix for Chance to get zero items (This item doesnt drop here)  ~5%
INSERT INTO `bcnm_loot` VALUES ('14', '13254', '95', '0');
INSERT INTO `bcnm_loot` VALUES ('14', '13253', '95', '0');
INSERT INTO `bcnm_loot` VALUES ('14', '13255', '95', '0');
INSERT INTO `bcnm_loot` VALUES ('14', '13252', '95', '0');
INSERT INTO `bcnm_loot` VALUES ('14', '13256', '95', '0');
INSERT INTO `bcnm_loot` VALUES ('14', '13259', '95', '0');
INSERT INTO `bcnm_loot` VALUES ('14', '13258', '95', '0');
INSERT INTO `bcnm_loot` VALUES ('14', '13260', '95', '0');
INSERT INTO `bcnm_loot` VALUES ('14', '13257', '95', '0');
INSERT INTO `bcnm_loot` VALUES ('14', '13292', '64', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13287', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13300', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13298', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13293', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13289', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13286', '64', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13294', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13296', '64', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13299', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13290', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13295', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13288', '64', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13291', '65', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13297', '64', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '13447', '30', '1');
INSERT INTO `bcnm_loot` VALUES ('14', '939', '166', '2'); -- Temp fix for Chance to get zero items (This item doesnt drop here) ~16.6% 
INSERT INTO `bcnm_loot` VALUES ('14', '4902', '10', '2');
INSERT INTO `bcnm_loot` VALUES ('14', '4814', '176', '2');
INSERT INTO `bcnm_loot` VALUES ('14', '4719', '176', '2');
INSERT INTO `bcnm_loot` VALUES ('14', '4172', '60', '2');
INSERT INTO `bcnm_loot` VALUES ('14', '4174', '60', '2');
INSERT INTO `bcnm_loot` VALUES ('14', '4621', '176', '2');
INSERT INTO `bcnm_loot` VALUES ('14', '895', '59', '3'); -- Scaled back this groups wiki %'s a bit to == 100
INSERT INTO `bcnm_loot` VALUES ('14', '700', '59', '3');
INSERT INTO `bcnm_loot` VALUES ('14', '653', '200', '3');
INSERT INTO `bcnm_loot` VALUES ('14', '1116', '59', '3');
INSERT INTO `bcnm_loot` VALUES ('14', '866', '90', '3');
INSERT INTO `bcnm_loot` VALUES ('14', '1122', '90', '3');
INSERT INTO `bcnm_loot` VALUES ('14', '703', '176', '3');
INSERT INTO `bcnm_loot` VALUES ('14', '654', '59', '3');
INSERT INTO `bcnm_loot` VALUES ('14', '749', '59', '3');
INSERT INTO `bcnm_loot` VALUES ('14', '859', '59', '3');
INSERT INTO `bcnm_loot` VALUES ('14', '746', '90', '3');
INSERT INTO `bcnm_loot` VALUES ('15', '18378', '222', '0');
INSERT INTO `bcnm_loot` VALUES ('15', '17699', '302', '0');
INSERT INTO `bcnm_loot` VALUES ('15', '17509', '245', '0');
INSERT INTO `bcnm_loot` VALUES ('15', '18005', '208', '0');
INSERT INTO `bcnm_loot` VALUES ('15', '1133', '0', '1'); -- Yes "0" on ffxiclopedia
INSERT INTO `bcnm_loot` VALUES ('15', '4486', '176', '1');
INSERT INTO `bcnm_loot` VALUES ('15', '4272', '176', '1');
INSERT INTO `bcnm_loot` VALUES ('15', '19026', '354', '2');
INSERT INTO `bcnm_loot` VALUES ('15', '19024', '165', '2');
INSERT INTO `bcnm_loot` VALUES ('15', '19025', '89', '2');
INSERT INTO `bcnm_loot` VALUES ('15', '14764', '586', '3');
INSERT INTO `bcnm_loot` VALUES ('15', '655', '184', '3');
INSERT INTO `bcnm_loot` VALUES ('15', '747', '207', '3');
INSERT INTO `bcnm_loot` VALUES ('15', '17842', '238', '4');
INSERT INTO `bcnm_loot` VALUES ('15', '14762', '250', '4');
INSERT INTO `bcnm_loot` VALUES ('15', '17700', '225', '4');
INSERT INTO `bcnm_loot` VALUES ('15', '18006', '275', '4');
INSERT INTO `bcnm_loot` VALUES ('15', '737', '122', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '4172', '54', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '644', '41', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '902', '81', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '702', '149', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '866', '54', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '4175', '27', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '700', '41', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '887', '95', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '703', '108', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '844', '135', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '738', '54', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '895', '14', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '830', '14', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '645', '68', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '4173', '14', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '1132', '135', '5');
INSERT INTO `bcnm_loot` VALUES ('15', '836', '96', '6');
INSERT INTO `bcnm_loot` VALUES ('15', '658', '27', '6');
INSERT INTO `bcnm_loot` VALUES ('15', '942', '164', '6');
INSERT INTO `bcnm_loot` VALUES ('15', '844', '260', '6');
INSERT INTO `bcnm_loot` VALUES ('15', '837', '96', '6');
INSERT INTO `bcnm_loot` VALUES ('15', '1132', '288', '6');
INSERT INTO `bcnm_loot` VALUES ('15', '1110', '41', '6');
INSERT INTO `bcnm_loot` VALUES ('16', '13056', '90', '0');
INSERT INTO `bcnm_loot` VALUES ('16', '939', '910', '0'); -- temp fix for 100% drop rate PCC (This item doesnt drop here) 91%
INSERT INTO `bcnm_loot` VALUES ('16', '939', '467', '1'); -- temp placeholder for the "chance to get no item" (This item doesnt drop here) 46.7%
INSERT INTO `bcnm_loot` VALUES ('16', '18086', '48', '1');
INSERT INTO `bcnm_loot` VALUES ('16', '18046', '61', '1');
INSERT INTO `bcnm_loot` VALUES ('16', '18210', '46', '1');
INSERT INTO `bcnm_loot` VALUES ('16', '15286', '302', '1');
INSERT INTO `bcnm_loot` VALUES ('16', '18350', '76', '1');
INSERT INTO `bcnm_loot` VALUES ('16', '939', '413', '2'); -- temp placeholder for the "chance to get no item" (This item doesnt drop here) 41.3%
INSERT INTO `bcnm_loot` VALUES ('16', '17696', '42', '2');
INSERT INTO `bcnm_loot` VALUES ('16', '17936', '77', '2');
INSERT INTO `bcnm_loot` VALUES ('16', '17693', '73', '2');
INSERT INTO `bcnm_loot` VALUES ('16', '15287', '258', '2');
INSERT INTO `bcnm_loot` VALUES ('16', '4717', '68', '2');
INSERT INTO `bcnm_loot` VALUES ('16', '4947', '55', '2');
INSERT INTO `bcnm_loot` VALUES ('16', '4858', '14', '2');
INSERT INTO `bcnm_loot` VALUES ('16', '4858', '114', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '4717', '174', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '4947', '138', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '769', '16', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '770', '17', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '771', '17', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '772', '18', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '773', '17', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '774', '16', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '775', '18', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '776', '16', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '749', '102', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '748', '120', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '699', '22', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '811', '18', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '793', '18', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '790', '20', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '808', '19', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '792', '21', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '788', '35', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '815', '17', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '798', '23', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '4172', '21', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '4174', '16', '3');
INSERT INTO `bcnm_loot` VALUES ('16', '4896', '116', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '4874', '113', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '4751', '137', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '4858', '67', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '4714', '99', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '811', '58', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '793', '52', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '790', '51', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '808', '65', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '792', '61', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '788', '63', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '815', '55', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '798', '62', '4');
INSERT INTO `bcnm_loot` VALUES ('16', '939', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('16', '914', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '837', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('17', '17827', '217', '1');
INSERT INTO `bcnm_loot` VALUES ('17', '17451', '174', '1');
INSERT INTO `bcnm_loot` VALUES ('17', '17793', '333', '1');
INSERT INTO `bcnm_loot` VALUES ('17', '17589', '174', '1');
INSERT INTO `bcnm_loot` VALUES ('17', '13402', '101', '2');
INSERT INTO `bcnm_loot` VALUES ('17', '19027', '43', '2');
INSERT INTO `bcnm_loot` VALUES ('17', '920', '275', '2');
INSERT INTO `bcnm_loot` VALUES ('17', '1013', '275', '2');
INSERT INTO `bcnm_loot` VALUES ('17', '19025', '203', '2');
INSERT INTO `bcnm_loot` VALUES ('17', '19026', '116', '2');
INSERT INTO `bcnm_loot` VALUES ('17', '655', '159', '3');
INSERT INTO `bcnm_loot` VALUES ('17', '747', '290', '3');
INSERT INTO `bcnm_loot` VALUES ('17', '13182', '406', '3');
INSERT INTO `bcnm_loot` VALUES ('17', '15325', '159', '4');
INSERT INTO `bcnm_loot` VALUES ('17', '14872', '217', '4');
INSERT INTO `bcnm_loot` VALUES ('17', '15181', '145', '4');
INSERT INTO `bcnm_loot` VALUES ('17', '15387', '159', '4');
INSERT INTO `bcnm_loot` VALUES ('17', '887', '101', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '645', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '902', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '702', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '737', '101', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '823', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '1465', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '700', '43', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '644', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '703', '58', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '738', '14', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '830', '58', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '895', '14', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '4174', '58', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '4175', '29', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '866', '72', '5');
INSERT INTO `bcnm_loot` VALUES ('17', '1110', '87', '6');
INSERT INTO `bcnm_loot` VALUES ('17', '658', '14', '6');
INSERT INTO `bcnm_loot` VALUES ('17', '836', '29', '6');
INSERT INTO `bcnm_loot` VALUES ('17', '837', '43', '6');
INSERT INTO `bcnm_loot` VALUES ('17', '942', '174', '6');
INSERT INTO `bcnm_loot` VALUES ('17', '844', '246', '6');
INSERT INTO `bcnm_loot` VALUES ('17', '1132', '159', '6');
INSERT INTO `bcnm_loot` VALUES ('79', '793', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('79', '792', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('79', '1311', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('79', '14666', '447', '3');
INSERT INTO `bcnm_loot` VALUES ('79', '14662', '487', '3');
INSERT INTO `bcnm_loot` VALUES ('79', '13175', '494', '4');
INSERT INTO `bcnm_loot` VALUES ('79', '13176', '449', '4');
INSERT INTO `bcnm_loot` VALUES ('79', '791', '51', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '801', '32', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '654', '39', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '702', '21', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '4173', '32', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '745', '55', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '784', '62', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '653', '81', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '802', '56', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '797', '195', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '652', '58', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '803', '38', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '773', '11', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '4175', '21', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '771', '15', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '805', '26', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '769', '21', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '700', '17', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '770', '9', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '810', '62', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '774', '11', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '775', '11', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '772', '11', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '776', '9', '5');
INSERT INTO `bcnm_loot` VALUES ('79', '15185', '55', '6');
INSERT INTO `bcnm_loot` VALUES ('79', '17440', '13', '5');
INSERT INTO `bcnm_loot` VALUES ('35', '852', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('35', '13014', '79', '1');
INSERT INTO `bcnm_loot` VALUES ('35', '0', '950', '1');
INSERT INTO `bcnm_loot` VALUES ('35', '15282', '53', '2');
INSERT INTO `bcnm_loot` VALUES ('35', '15275', '79', '2');
INSERT INTO `bcnm_loot` VALUES ('35', '15278', '157', '2');
INSERT INTO `bcnm_loot` VALUES ('35', '694', '184', '2');
INSERT INTO `bcnm_loot` VALUES ('35', '690', '368', '2');
INSERT INTO `bcnm_loot` VALUES ('35', '652', '79', '2');
INSERT INTO `bcnm_loot` VALUES ('35', '0', '600', '3');
INSERT INTO `bcnm_loot` VALUES ('35', '15282', '53', '3');
INSERT INTO `bcnm_loot` VALUES ('35', '15275', '79', '3');
INSERT INTO `bcnm_loot` VALUES ('35', '15278', '157', '3');
INSERT INTO `bcnm_loot` VALUES ('35', '694', '184', '3');
INSERT INTO `bcnm_loot` VALUES ('35', '690', '368', '3');
INSERT INTO `bcnm_loot` VALUES ('35', '652', '79', '3');
INSERT INTO `bcnm_loot` VALUES ('35', '15285', '105', '4');
INSERT INTO `bcnm_loot` VALUES ('35', '15279', '105', '4');
INSERT INTO `bcnm_loot` VALUES ('35', '651', '131', '4');
INSERT INTO `bcnm_loot` VALUES ('35', '643', '131', '4');
INSERT INTO `bcnm_loot` VALUES ('35', '644', '79', '4');
INSERT INTO `bcnm_loot` VALUES ('35', '736', '79', '4');
INSERT INTO `bcnm_loot` VALUES ('35', '795', '131', '4');
INSERT INTO `bcnm_loot` VALUES ('35', '17867', '552', '5');
INSERT INTO `bcnm_loot` VALUES ('35', '4877', '263', '5');
INSERT INTO `bcnm_loot` VALUES ('35', '4878', '210', '5');
INSERT INTO `bcnm_loot` VALUES ('35', '4876', '289', '5');
INSERT INTO `bcnm_loot` VALUES ('35', '4868', '105', '5');
INSERT INTO `bcnm_loot` VALUES ('35', '4751', '79', '5');
INSERT INTO `bcnm_loot` VALUES ('35', '5070', '421', '5');
INSERT INTO `bcnm_loot` VALUES ('35', '4947', '79', '5');
INSERT INTO `bcnm_loot` VALUES ('35', '15271', '552', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '15272', '131', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '809', '0', '6'); -- yes 0%
INSERT INTO `bcnm_loot` VALUES ('35', '15276', '79', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '645', '105', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '15281', '26', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '4132', '184', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '796', '79', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '15273', '157', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '653', '210', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '799', '26', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '15283', '263', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '15277', '105', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '15280', '105', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '15274', '131', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '744', '79', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '806', '131', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '0', '600', '6');
INSERT INTO `bcnm_loot` VALUES ('35', '15271', '552', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '15272', '131', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '809', '0', '7'); -- yes 0%
INSERT INTO `bcnm_loot` VALUES ('35', '15276', '79', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '645', '105', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '15281', '26', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '4132', '184', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '796', '79', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '15273', '157', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '653', '210', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '799', '26', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '15283', '263', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '15277', '105', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '15280', '105', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '15274', '131', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '744', '79', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '806', '131', '7');
INSERT INTO `bcnm_loot` VALUES ('35', '0', '600', '7');
-- limbus                      lootID,ItemID,Roll,lootgroup
-- SE Appollyon first floor
INSERT INTO `bcnm_loot` VALUES ('110', '1875', '1000', '0'); -- ancient beastcoin*4
INSERT INTO `bcnm_loot` VALUES ('110', '1875', '1000', '1'); 
INSERT INTO `bcnm_loot` VALUES ('110', '1875', '1000', '2'); 
INSERT INTO `bcnm_loot` VALUES ('110', '1875', '1000', '3'); 
INSERT INTO `bcnm_loot` VALUES ('110', '1939', '350', '4'); --  RDM,
INSERT INTO `bcnm_loot` VALUES ('110', '1941', '278', '4'); --  THF,
INSERT INTO `bcnm_loot` VALUES ('110', '1959', '174', '4'); --   SMN,
INSERT INTO `bcnm_loot` VALUES ('110', '1949', '200', '4');  --  BRD
INSERT INTO `bcnm_loot` VALUES ('110', '1945', '47', '5');  --  DRK,
INSERT INTO `bcnm_loot` VALUES ('110', '1951', '49', '5');  --  RNG,
INSERT INTO `bcnm_loot` VALUES ('110', '1955', '200', '5');  --  NIN,
INSERT INTO `bcnm_loot` VALUES ('110', '2659', '62', '5');  --  COR,
INSERT INTO `bcnm_loot` VALUES ('110', '2715', '407', '5');  --  DNC
-- -------------------------------------
-- SE Appollyon Second floor
-- -------------------------------------
INSERT INTO `bcnm_loot` VALUES ('111', '1875', '1000', '0'); -- ancient beastcoin*4
INSERT INTO `bcnm_loot` VALUES ('111', '1875', '1000', '1'); 
INSERT INTO `bcnm_loot` VALUES ('111', '1875', '1000', '2'); 
INSERT INTO `bcnm_loot` VALUES ('111', '1875', '1000', '3'); 
INSERT INTO `bcnm_loot` VALUES ('111', '1959', '47', '4'); --   SMN,
INSERT INTO `bcnm_loot` VALUES ('111', '1949', '30', '4');  --  BRD
INSERT INTO `bcnm_loot` VALUES ('111', '1943', '200', '4'); -- PLD,
INSERT INTO `bcnm_loot` VALUES ('111', '1947', '460', '4'); --  BST,
INSERT INTO `bcnm_loot` VALUES ('111', '2661', '400', '4'); --  PUP
INSERT INTO `bcnm_loot` VALUES ('111', '1951', '20', '5');  --  RNG,
INSERT INTO `bcnm_loot` VALUES ('111', '1955', '80', '5');  --  NIN,
INSERT INTO `bcnm_loot` VALUES ('111', '1945', '90', '5');  --  DRK,
INSERT INTO `bcnm_loot` VALUES ('111', '2659', '100', '5');  --  COR,
INSERT INTO `bcnm_loot` VALUES ('111', '2715', '120', '5');  --  DNC
-- SE Appollyon Third floor
-- -------------------------------------
INSERT INTO `bcnm_loot` VALUES ('112', '1875', '1000', '0'); -- ancient beastcoin*4
INSERT INTO `bcnm_loot` VALUES ('112', '1875', '1000', '1'); 
INSERT INTO `bcnm_loot` VALUES ('112', '1875', '1000', '2'); 
INSERT INTO `bcnm_loot` VALUES ('112', '1875', '1000', '3'); 
INSERT INTO `bcnm_loot` VALUES ('112', '1955', '59', '4');  --  NIN,
INSERT INTO `bcnm_loot` VALUES ('112', '1959', '139', '4'); --   SMN,
INSERT INTO `bcnm_loot` VALUES ('112', '1949', '39', '4');  --  BRD
INSERT INTO `bcnm_loot` VALUES ('112', '1681', '39', '4'); --   Light Steel 
INSERT INTO `bcnm_loot` VALUES ('112', '645', '39', '4');  --  Darksteel Ore
INSERT INTO `bcnm_loot` VALUES ('112', '1933', '627', '4'); --  MNK,
INSERT INTO `bcnm_loot` VALUES ('112', '1945', '159', '5');  --  DRK,
INSERT INTO `bcnm_loot` VALUES ('112', '1951', '139', '5');  --  RNG,
INSERT INTO `bcnm_loot` VALUES ('112', '2659', '39', '5');  --  COR,
INSERT INTO `bcnm_loot` VALUES ('112', '664', '20', '5');  --  Darksteel Sheet
INSERT INTO `bcnm_loot` VALUES ('112', '646', '20', '5');  --   Adaman Ore
INSERT INTO `bcnm_loot` VALUES ('112', '1931', '200', '5'); --  WAR,
-- ---SE Appollyon fourth floor-------------------------
INSERT INTO `bcnm_loot` VALUES ('113', '1875', '1000', '0'); -- ancient beastcoin*5
INSERT INTO `bcnm_loot` VALUES ('113', '1875', '1000', '1'); 
INSERT INTO `bcnm_loot` VALUES ('113', '1875', '1000', '2'); 
INSERT INTO `bcnm_loot` VALUES ('113', '1875', '1000', '3'); 
INSERT INTO `bcnm_loot` VALUES ('113', '1875', '1000', '4'); 
INSERT INTO `bcnm_loot` VALUES ('113', '1935', '220', '5'); --  WHM,
INSERT INTO `bcnm_loot` VALUES ('113', '1937', '300', '5'); -- BLM, 
INSERT INTO `bcnm_loot` VALUES ('113', '1957', '260', '5'); --  DRG, 
INSERT INTO `bcnm_loot` VALUES ('113', '1953', '340', '5');  --  SAM,
INSERT INTO `bcnm_loot` VALUES ('113', '2657', '220', '6');  --  BLU,
INSERT INTO `bcnm_loot` VALUES ('113', '2717', '180', '6');  --  SCH
INSERT INTO `bcnm_loot` VALUES ('113', '1931', '300', '6');  -- WAR,
INSERT INTO `bcnm_loot` VALUES ('113', '1909', '1000', '7'); --  Smalt Chip,
INSERT INTO `bcnm_loot` VALUES ('113', '2127', '59', '8');  --  metal chip
INSERT INTO `bcnm_loot` VALUES ('113', '1875', '100', '8'); 
--  ----NE APOLLYON FIRST FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('114', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('114', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('114', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('114', '1875', '1000', '3');

INSERT INTO `bcnm_loot` VALUES ('114', '1953', '304', '4'); -- SAM,
INSERT INTO `bcnm_loot` VALUES ('114', '1943', '18', '4'); --  PLD,
INSERT INTO `bcnm_loot` VALUES ('114', '1941', '200', '4'); -- THF,
INSERT INTO `bcnm_loot` VALUES ('114', '2715', '200', '4'); -- DNC
INSERT INTO `bcnm_loot` VALUES ('114', '2661', '36', '4'); -- PUP

INSERT INTO `bcnm_loot` VALUES ('114', '1933', '18', '5'); -- MNK, 
INSERT INTO `bcnm_loot` VALUES ('114', '1939', '36', '5'); -- RDM,
INSERT INTO `bcnm_loot` VALUES ('114', '1935', '411', '5'); -- WHM,
INSERT INTO `bcnm_loot` VALUES ('114', '2717', '482', '5'); --  SCH,
INSERT INTO `bcnm_loot` VALUES ('114', '1947', '18', '5'); -- BST,

--  ----NE APOLLYON SECOND FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('115', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('115', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('115', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('115', '1875', '1000', '3');

INSERT INTO `bcnm_loot` VALUES ('115', '1947', '26', '4'); -- BST,
INSERT INTO `bcnm_loot` VALUES ('115', '1933', '53', '4'); -- MNK, 
INSERT INTO `bcnm_loot` VALUES ('115', '1943', '26', '4'); -- PLD,
INSERT INTO `bcnm_loot` VALUES ('115', '2661', '26', '4'); -- PUP
INSERT INTO `bcnm_loot` VALUES ('115', '1937', '395', '4'); -- BLM

INSERT INTO `bcnm_loot` VALUES ('115', '1957', '289', '5'); -- DRG,
INSERT INTO `bcnm_loot` VALUES ('115', '1941', '53', '5'); -- THF,
INSERT INTO `bcnm_loot` VALUES ('115', '1939', '112', '5'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('115', '2657', '477', '5'); -- BLU,

--  ----NE APOLLYON thIRd FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('116', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('116', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('116', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('116', '1875', '1000', '3');

INSERT INTO `bcnm_loot` VALUES ('116', '1931', '788', '4'); -- WAR,
INSERT INTO `bcnm_loot` VALUES ('116', '1939', '30', '4'); -- RDM,
INSERT INTO `bcnm_loot` VALUES ('116', '1953', '130', '4'); -- SAM,
INSERT INTO `bcnm_loot` VALUES ('116', '1957', '100', '4'); --  DRG
INSERT INTO `bcnm_loot` VALUES ('116', '1947', '90', '4'); -- BST,

INSERT INTO `bcnm_loot` VALUES ('116', '1933', '30', '5'); -- MNK,
INSERT INTO `bcnm_loot` VALUES ('116', '1941', '99', '5'); -- THF
INSERT INTO `bcnm_loot` VALUES ('116', '2661', '61', '5'); -- PUP
INSERT INTO `bcnm_loot` VALUES ('116', '2715', '30', '5'); -- DNC
INSERT INTO `bcnm_loot` VALUES ('116', '1943', '160', '5'); -- PLD

INSERT INTO `bcnm_loot` VALUES ('116', '1633', '30', '6'); -- Clot Plasma
INSERT INTO `bcnm_loot` VALUES ('116', '821', '40', '6'); -- Rainbow Thread

INSERT INTO `bcnm_loot` VALUES ('116', '1311', '50', '7'); -- Oxblood
INSERT INTO `bcnm_loot` VALUES ('116', '1883', '40', '7'); -- Shell Powder
INSERT INTO `bcnm_loot` VALUES ('116', '2004', '20', '7'); -- Carapace Powder

--  ----NE APOLLYON FOURTH FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('117', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('117', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('117', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('117', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('117', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('117', '1875', '1000', '5');

INSERT INTO `bcnm_loot` VALUES ('117', '1949', '326', '6'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('117', '1945', '256', '6'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('117', '1951', '395', '6'); -- RNG

INSERT INTO `bcnm_loot` VALUES ('117', '1959', '279', '7'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('117', '1955', '256', '7'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('117', '2659', '326', '7'); -- COR

--  ----NE APOLLYON FIVE FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('118', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('118', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('118', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('118', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('118', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('118', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('118', '1875', '1000', '6');
INSERT INTO `bcnm_loot` VALUES ('118', '1875', '100', '7');
INSERT INTO `bcnm_loot` VALUES ('118', '2127', '59', '7'); -- Metal Chip. 
INSERT INTO `bcnm_loot` VALUES ('118', '1910', '1000', '8'); -- Smoky Chip.

--  ----SW APOLLYON FIRST FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('119', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('119', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('119', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('119', '1875', '1000', '3');

INSERT INTO `bcnm_loot` VALUES ('119', '1949', '464', '4');-- BRD
INSERT INTO `bcnm_loot` VALUES ('119', '1945', '250', '4');-- DRK 
INSERT INTO `bcnm_loot` VALUES ('119', '1953', '110', '4');-- SAM 
INSERT INTO `bcnm_loot` VALUES ('119', '1937', '71', '4');-- BLM 

INSERT INTO `bcnm_loot` VALUES ('119', '1931', '180', '5');-- WAR
INSERT INTO `bcnm_loot` VALUES ('119', '2657', '210', '5');-- BLU
INSERT INTO `bcnm_loot` VALUES ('119', '2717', '111', '5');-- SCH
INSERT INTO `bcnm_loot` VALUES ('119', '1935', '107', '5');-- WHM

--  ----SW APOLLYON SECOND FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('120', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('120', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('120', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('120', '1875', '1000', '3');

INSERT INTO `bcnm_loot` VALUES ('120', '1951', '154', '4');-- RNG
INSERT INTO `bcnm_loot` VALUES ('120', '1935', '95', '4');-- WHM
INSERT INTO `bcnm_loot` VALUES ('120', '1959', '269', '4');-- SMN

INSERT INTO `bcnm_loot` VALUES ('120', '1937', '106', '5');-- BLM
INSERT INTO `bcnm_loot` VALUES ('120', '1931', '77', '5');-- WAR
INSERT INTO `bcnm_loot` VALUES ('120', '2659', '423', '5');-- COR
INSERT INTO `bcnm_loot` VALUES ('120', '1957', '110', '5');-- DRG

--  ----SW APOLLYON THIRD FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('121', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('121', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('121', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('121', '1875', '1000', '3');


INSERT INTO `bcnm_loot` VALUES ('121', '1955', '595', '4');-- NIN
INSERT INTO `bcnm_loot` VALUES ('121', '1957', '100', '4');-- DRG
INSERT INTO `bcnm_loot` VALUES ('121', '1937', '24', '4');-- BLM
INSERT INTO `bcnm_loot` VALUES ('121', '1953', '48', '4');-- SAM

INSERT INTO `bcnm_loot` VALUES ('121', '1931', '120', '5');-- WAR
INSERT INTO `bcnm_loot` VALUES ('121', '1953', '48', '5');-- SAM
INSERT INTO `bcnm_loot` VALUES ('121', '1935', '24', '5');-- WHM
INSERT INTO `bcnm_loot` VALUES ('121', '2657', '24', '5');-- BLU
INSERT INTO `bcnm_loot` VALUES ('121', '2717', '71', '5');-- SCH

INSERT INTO `bcnm_loot` VALUES ('121', '1311', '32', '6');-- Oxblood
INSERT INTO `bcnm_loot` VALUES ('121', '1883', '40', '6');-- Shell Powder
INSERT INTO `bcnm_loot` VALUES ('121', '1681', '31', '6');-- Light Steel
INSERT INTO `bcnm_loot` VALUES ('121', '1633', '71', '6');-- Clot Plasma
INSERT INTO `bcnm_loot` VALUES ('121', '645', '31', '6');-- Darksteel Ore
INSERT INTO `bcnm_loot` VALUES ('121', '664', '63', '6');-- Darksteel Sheet
INSERT INTO `bcnm_loot` VALUES ('121', '646', '31', '6');-- Adaman Ore
INSERT INTO `bcnm_loot` VALUES ('121', '821', '63', '6');-- Rainbow Thread

--  ----SW APOLLYON Fourth FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('122', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('122', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('122', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('122', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('122', '1875', '1000', '4');

INSERT INTO `bcnm_loot` VALUES ('122', '1941', '468', '5');-- THF
INSERT INTO `bcnm_loot` VALUES ('122', '1947', '340', '5');-- BST 
INSERT INTO `bcnm_loot` VALUES ('122', '1933', '255', '5');-- MNK
INSERT INTO `bcnm_loot` VALUES ('122', '1939', '191', '5');-- RDM

INSERT INTO `bcnm_loot` VALUES ('122', '1943', '170', '6');-- PLD 
INSERT INTO `bcnm_loot` VALUES ('122', '2661', '340', '6');-- PUP
INSERT INTO `bcnm_loot` VALUES ('122', '2715', '170', '6');-- DNC

INSERT INTO `bcnm_loot` VALUES ('122', '1987', '1000', '7');-- Charcoal Chip
INSERT INTO `bcnm_loot` VALUES ('122', '2127', '59', '8');-- Metal Chip
INSERT INTO `bcnm_loot` VALUES ('122', '1875', '100', '8');
--  ----NW APOLLYON FIRST FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('123', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('123', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('123', '1937', '25', '2');--  BLM,
INSERT INTO `bcnm_loot` VALUES ('123', '2657', '175', '2');--  BLU,
INSERT INTO `bcnm_loot` VALUES ('123', '1957', '100', '2');--  DRG,
INSERT INTO `bcnm_loot` VALUES ('123', '1943', '25', '2');--  PLD,
INSERT INTO `bcnm_loot` VALUES ('123', '1953', '250', '2');--  SAM,
INSERT INTO `bcnm_loot` VALUES ('123', '2717', '75', '2');--  SCH,
INSERT INTO `bcnm_loot` VALUES ('123', '1931', '225', '2');--  WAR,
INSERT INTO `bcnm_loot` VALUES ('123', '1935', '50', '2');--  WHM
--  ----NW APOLLYON SECOND FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('124', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('124', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('124', '1943', '235', '2');--  BRD,
INSERT INTO `bcnm_loot` VALUES ('124', '2659', '59', '2');--  COR,
INSERT INTO `bcnm_loot` VALUES ('124', '1945', '235', '2');--  DRK,
INSERT INTO `bcnm_loot` VALUES ('124', '1955', '147', '2');--  NIN,
INSERT INTO `bcnm_loot` VALUES ('124', '1951', '118', '2');--  RNG,
INSERT INTO `bcnm_loot` VALUES ('124', '1959', '176', '2');--  SMN,
INSERT INTO `bcnm_loot` VALUES ('124', '1935', '110', '2');--  WHM 
--  ----NW APOLLYON THIRD FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('125', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('125', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('125', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('125', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('125', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('125', '1947', '133', '5');--  BST,
INSERT INTO `bcnm_loot` VALUES ('125', '1933', '133', '5');--  MNK,
INSERT INTO `bcnm_loot` VALUES ('125', '1943', '133', '5');--  PLD,
INSERT INTO `bcnm_loot` VALUES ('125', '2661', '133', '5');--  PUP,
INSERT INTO `bcnm_loot` VALUES ('125', '1939', '110', '5');--  RDM,
INSERT INTO `bcnm_loot` VALUES ('125', '1941', '400', '5');--  THF,
INSERT INTO `bcnm_loot` VALUES ('125', '646', '50', '6');--  Adaman Ore,
INSERT INTO `bcnm_loot` VALUES ('125', '1633', '50', '6');--  Clot Plasma,
INSERT INTO `bcnm_loot` VALUES ('125', '664', '50', '6');--  Darksteel Sheet,
INSERT INTO `bcnm_loot` VALUES ('125', '645', '50', '6');--  Darksteel Ore,
INSERT INTO `bcnm_loot` VALUES ('125', '1311', '50', '6');--  Oxblood,
INSERT INTO `bcnm_loot` VALUES ('125', '1681', '50', '6');--  Light Steel,
INSERT INTO `bcnm_loot` VALUES ('125', '821', '50', '6');--  Rainbow Thread,
INSERT INTO `bcnm_loot` VALUES ('125', '1883', '50', '6');--  Shell Powder
--  ----NW APOLLYON FOURTH FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('126', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('126', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('126', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('126', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('126', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('126', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('126', '1875', '1000', '6');
INSERT INTO `bcnm_loot` VALUES ('126', '1875', '1000', '7');
INSERT INTO `bcnm_loot` VALUES ('126', '1937', '80', '8');--  BLM,
INSERT INTO `bcnm_loot` VALUES ('126', '2657', '70', '8');--  BLU,
INSERT INTO `bcnm_loot` VALUES ('126', '1949', '48', '8');--  BRD
INSERT INTO `bcnm_loot` VALUES ('126', '1947', '30', '8');--  BST,
INSERT INTO `bcnm_loot` VALUES ('126', '2659', '25', '8');--  COR,
INSERT INTO `bcnm_loot` VALUES ('126', '1957', '19', '8');--  DRG,
INSERT INTO `bcnm_loot` VALUES ('126', '1945', '48', '8');--  DRK,
INSERT INTO `bcnm_loot` VALUES ('126', '1933', '90', '8');--  MNK,
INSERT INTO `bcnm_loot` VALUES ('126', '1955', '00', '8');--  NIN,
INSERT INTO `bcnm_loot` VALUES ('126', '2661', '48', '8');--  PUP,
INSERT INTO `bcnm_loot` VALUES ('126', '1939', '136', '8');--  RDM,
INSERT INTO `bcnm_loot` VALUES ('126', '1951', '80', '8');--  RNG,
INSERT INTO `bcnm_loot` VALUES ('126', '1953', '110', '8');--  SAM,
INSERT INTO `bcnm_loot` VALUES ('126', '1959', '95', '8');--  SMN,
INSERT INTO `bcnm_loot` VALUES ('126', '2715', '123', '8');--  DNC,
INSERT INTO `bcnm_loot` VALUES ('126', '1935', '48', '8');--  WHM
--  ----NW APOLLYON FIfth FLOOR ----------------------------
INSERT INTO `bcnm_loot` VALUES ('127', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('127', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('127', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('127', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('127', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('127', '1937', '109', '5');--  BLM,
INSERT INTO `bcnm_loot` VALUES ('127', '2657', '152', '5');--  BLU,
INSERT INTO `bcnm_loot` VALUES ('127', '1949', '283', '5');--  BRD,
INSERT INTO `bcnm_loot` VALUES ('127', '1947', '109', '5');--  BST,
INSERT INTO `bcnm_loot` VALUES ('127', '2659', '65', '5');--  COR,
INSERT INTO `bcnm_loot` VALUES ('127', '2715', '130', '5');--  DNC,
INSERT INTO `bcnm_loot` VALUES ('127', '1957', '65', '6');--  DRG,
INSERT INTO `bcnm_loot` VALUES ('127', '1945', '174', '6');--  DRK,
INSERT INTO `bcnm_loot` VALUES ('127', '1933', '130', '6');--  MNK,
INSERT INTO `bcnm_loot` VALUES ('127', '1955', '196', '6');--  NIN,
INSERT INTO `bcnm_loot` VALUES ('127', '1943', '174', '6');--  PLD,
INSERT INTO `bcnm_loot` VALUES ('127', '2661', '174', '6');--  PUP,
INSERT INTO `bcnm_loot` VALUES ('127', '1939', '109', '6');--  RDM
INSERT INTO `bcnm_loot` VALUES ('127', '1951', '130', '7');--  RNG,
INSERT INTO `bcnm_loot` VALUES ('127', '1953', '304', '7');--  SAM,
INSERT INTO `bcnm_loot` VALUES ('127', '2717', '87', '7');--  SCH,
INSERT INTO `bcnm_loot` VALUES ('127', '1959', '217', '7');--  SMN,
INSERT INTO `bcnm_loot` VALUES ('127', '1941', '174', '7');--  THF,
INSERT INTO `bcnm_loot` VALUES ('127', '1931', '130', '7');--  WAR,
INSERT INTO `bcnm_loot` VALUES ('127', '1935', '109', '7');--  WHM
INSERT INTO `bcnm_loot` VALUES ('127', '1988', '1000', '8');-- magenta-chip
INSERT INTO `bcnm_loot` VALUES ('127', '2127', '59', '9');-- Metal Chip
INSERT INTO `bcnm_loot` VALUES ('127', '1875', '100', '9');
-- ----------  CENTRAL APOLLYON --------------------------------

INSERT INTO `bcnm_loot` VALUES ('128', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('128', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('128', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('128', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('128', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('128', '1925', '659', '5'); -- Omega's Eye
INSERT INTO `bcnm_loot` VALUES ('128', '1927', '394', '5'); -- Omega's Foreleg
INSERT INTO `bcnm_loot` VALUES ('128', '1928', '388', '5'); -- Omega's Hind Leg
INSERT INTO `bcnm_loot` VALUES ('128', '1929', '404', '5'); -- Omega's Tail

INSERT INTO `bcnm_loot` VALUES ('128', '1928', '394', '6'); -- Omega's Hind Leg
INSERT INTO `bcnm_loot` VALUES ('128', '1929', '402', '6'); -- Omega's Tail
INSERT INTO `bcnm_loot` VALUES ('128', '1925', '659', '6'); -- Omega's Eye
INSERT INTO `bcnm_loot` VALUES ('128', '1927', '383', '6'); -- Omega's Foreleg

INSERT INTO `bcnm_loot` VALUES ('128', '1926', '265', '7'); -- Omega's Heart
INSERT INTO `bcnm_loot` VALUES ('128', '1875', '100', '7');
-- -----------------------------------------------------------------

INSERT INTO `bcnm_loot` VALUES ('129', '1933', '9', '0'); -- Ancient Brass (MNK)(0%)
INSERT INTO `bcnm_loot` VALUES ('129', '1931', '53', '0'); -- Argyro Rivet (WAR)(5.3%)
INSERT INTO `bcnm_loot` VALUES ('129', '1959', '6', '0'); -- Astral Leather (SMN)(0.6%)
INSERT INTO `bcnm_loot` VALUES ('129', '1935', '12', '0'); -- Benedict Yarn (WHM)(1.2%)
INSERT INTO `bcnm_loot` VALUES ('129', '1945', '29', '0'); -- Black Rivet (DRK)(2.9%)
INSERT INTO `bcnm_loot` VALUES ('129', '1957', '12', '0'); -- Blue Rivet (DRG)(1.2%)
INSERT INTO `bcnm_loot` VALUES ('129', '1949', '35', '0'); -- Brown Doeskin (BRD)(3.5%)
INSERT INTO `bcnm_loot` VALUES ('129', '2659', '35', '0'); -- Canvas Toile (COR)(3.5%)
INSERT INTO `bcnm_loot` VALUES ('129', '1939', '12', '0'); -- Cardinal Cloth (RDM) (1.2%)
INSERT INTO `bcnm_loot` VALUES ('129', '1951', '12', '0'); -- Charcoal Cotton (RNG) (1.2%)
INSERT INTO `bcnm_loot` VALUES ('129', '2661', '12', '0'); -- Corduroy Cloth (PUP) (1.2%)
INSERT INTO `bcnm_loot` VALUES ('129', '1937', '18', '0'); -- Diabolic Yarn (BLM)(1.8%)
INSERT INTO `bcnm_loot` VALUES ('129', '1955', '29', '0'); -- Ebony Lacquer (NIN) (2.9%)
INSERT INTO `bcnm_loot` VALUES ('129', '2717', '12', '0'); -- Electrum Stud (SCH)(1.2%)
INSERT INTO `bcnm_loot` VALUES ('129', '1947', '12', '0'); -- Fetid Lanolin (BST)(1.2%)
INSERT INTO `bcnm_loot` VALUES ('129', '2657', '18', '0'); -- Flameshun Cloth (BLU)(1.8%)
INSERT INTO `bcnm_loot` VALUES ('129', '2715', '5', '0'); -- Gold Stud (DNC) (0%)
INSERT INTO `bcnm_loot` VALUES ('129', '1953', '35', '0'); -- Kurogane (SAM)(3.5%)
INSERT INTO `bcnm_loot` VALUES ('129', '1941', '41', '0'); -- Light Filament (THF)(4.1%)
INSERT INTO `bcnm_loot` VALUES ('129', '1943', '18', '0'); -- White Rivet (PLD)(1.8%)
INSERT INTO `bcnm_loot` VALUES ('129', '1987', '53', '0'); -- Charcoal Chip (5.3%)
INSERT INTO `bcnm_loot` VALUES ('129', '1988', '76', '0'); -- Magenta Chip (7.6%)
INSERT INTO `bcnm_loot` VALUES ('129', '1909', '64', '0'); -- Smalt Chip (6.4%)
INSERT INTO `bcnm_loot` VALUES ('129', '1910', '41', '0'); -- Smoky Chip (4.1%)
INSERT INTO `bcnm_loot` VALUES ('129', '646', '50', '1');--  Adaman Ore,
INSERT INTO `bcnm_loot` VALUES ('129', '1633', '50', '1');--  Clot Plasma,
INSERT INTO `bcnm_loot` VALUES ('129', '664', '50', '1');--  Darksteel Sheet,
INSERT INTO `bcnm_loot` VALUES ('129', '645', '50', '1');--  Darksteel Ore,
INSERT INTO `bcnm_loot` VALUES ('129', '1311', '50', '1');--  Oxblood,
INSERT INTO `bcnm_loot` VALUES ('129', '1681', '50', '1');--  Light Steel,
INSERT INTO `bcnm_loot` VALUES ('129', '821', '50', '1');--  Rainbow Thread,
INSERT INTO `bcnm_loot` VALUES ('129', '1883', '50', '1');--  Shell Powder

-- ------------------------------------------------------------------------------------



-- Temenos_Northern_Tower --------------------------------------------------------------
-- F1
INSERT INTO `bcnm_loot` VALUES ('130', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('130', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('130', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('130', '1954', '159', '3'); -- NIN 
INSERT INTO `bcnm_loot` VALUES ('130', '1940', '146', '3'); -- THF
INSERT INTO `bcnm_loot` VALUES ('130', '1932', '85', '3'); -- MNK
INSERT INTO `bcnm_loot` VALUES ('130', '1956', '171', '3'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('130', '1934', '110', '3'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('130', '2658', '220', '3'); -- COR 
INSERT INTO `bcnm_loot` VALUES ('130', '2716', '98', '3'); -- SCH

-- F2
INSERT INTO `bcnm_loot` VALUES ('131', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('131', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('131', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('131', '1932', '333', '3'); -- MNK
INSERT INTO `bcnm_loot` VALUES ('131', '1954', '200', '3'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('131', '1950', '100', '3'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('131', '1940', '90', '3'); -- THF
INSERT INTO `bcnm_loot` VALUES ('131', '1942', '70', '3'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('131', '1934', '90', '3'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('131', '1936', '100', '3'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('131', '1958', '90', '3'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('131', '2656', '67', '3'); -- BLU
INSERT INTO `bcnm_loot` VALUES ('131', '1956', '167', '3'); -- DRG

-- F3
INSERT INTO `bcnm_loot` VALUES ('132', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('132', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('132', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('132', '1956', '27', '3'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('132', '1932', '324', '3'); -- MNK
INSERT INTO `bcnm_loot` VALUES ('132', '1950', '80', '3'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('132', '1934', '189', '3'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('132', '1930', '50', '3'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('132', '1940', '27', '4'); -- THF
INSERT INTO `bcnm_loot` VALUES ('132', '1936', '81', '4'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('132', '1944', '80', '4'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('132', '1958', '81', '4'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('132', '2658', '270', '4'); -- COR
INSERT INTO `bcnm_loot` VALUES ('132', '2714', '108', '4'); -- DNC

-- F4
INSERT INTO `bcnm_loot` VALUES ('133', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('133', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('133', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('133', '1942', '90', '3'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('133', '1934', '435', '3'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('133', '1956', '80', '3'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('133', '1940', '174', '3'); -- THF
INSERT INTO `bcnm_loot` VALUES ('133', '1958', '87', '3'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('133', '1954', '90', '3'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('133', '1936', '87', '3'); -- BLM 
INSERT INTO `bcnm_loot` VALUES ('133', '1930', '43', '3'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('133', '2656', '27', '3'); -- BLU
INSERT INTO `bcnm_loot` VALUES ('133', '2658', '261', '3'); -- COR

-- F5
INSERT INTO `bcnm_loot` VALUES ('134', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('134', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('134', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('134', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('134', '1954', '67', '4'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('134', '1940', '353', '4'); -- THF
INSERT INTO `bcnm_loot` VALUES ('134', '1936', '87', '4'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('134', '1956', '110', '4'); -- DRG 
INSERT INTO `bcnm_loot` VALUES ('134', '1958', '87', '4'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('134', '1942', '50', '4'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('134', '1950', '60', '4'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('134', '1932', '59', '4'); -- MNK
INSERT INTO `bcnm_loot` VALUES ('134', '2716', '100', '4'); -- SCH
INSERT INTO `bcnm_loot` VALUES ('134', '2714', '110', '4'); -- DNC

-- F6
INSERT INTO `bcnm_loot` VALUES ('135', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('135', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('135', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('135', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('135', '1954', '263', '4'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('135', '1932', '59', '4'); -- MNK
INSERT INTO `bcnm_loot` VALUES ('135', '1942', '53', '4'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('135', '1934', '60', '4'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('135', '1956', '526', '4'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('135', '1930', '60', '5'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('135', '1936', '53', '5'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('135', '1950', '158', '5'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('135', '2716', '105', '5'); -- SCH

-- F7
INSERT INTO `bcnm_loot` VALUES ('136', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('136', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('136', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('136', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('136', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('136', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('136', '1956', '240', '6'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('136', '1932', '120', '6'); -- MNK
INSERT INTO `bcnm_loot` VALUES ('136', '1940', '200', '6'); -- THF
INSERT INTO `bcnm_loot` VALUES ('136', '1934', '40', '7'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('136', '1954', '120', '7'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('136', '2658', '200', '7'); -- COR
INSERT INTO `bcnm_loot` VALUES ('136', '2716', '80', '7'); -- SCH 
INSERT INTO `bcnm_loot` VALUES ('136', '1875', '100', '8');
INSERT INTO `bcnm_loot` VALUES ('136', '2127', '55', '8'); -- Metal Chip
INSERT INTO `bcnm_loot` VALUES ('136', '1904', '1000', '9'); -- Ivory Chip

-- Temenos_Western_Tower --------------------------------------------------------------
-- F1
INSERT INTO `bcnm_loot` VALUES ('137', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('137', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('137', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('137', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('137', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('137', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('137', '1948', '172', '6'); -- BRD 
INSERT INTO `bcnm_loot` VALUES ('137', '1938', '138', '6'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('137', '1952', '138', '6'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('137', '1958', '207', '6'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('137', '1930', '241', '6'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('137', '2656', '172', '6'); -- BLU


-- F2
INSERT INTO `bcnm_loot` VALUES ('138', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('138', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('138', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('138', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('138', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('138', '1948', '179', '5'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('138', '1938', '571', '5'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('138', '1944', '71', '5'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('138', '1952', '179', '5'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('138', '1946', '120', '6'); -- BST
INSERT INTO `bcnm_loot` VALUES ('138', '1934', '71', '6'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('138', '1930', '143', '6'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('138', '2660', '143', '6'); -- PUP


-- F3
INSERT INTO `bcnm_loot` VALUES ('139', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('139', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('139', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('139', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('139', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('139', '1948', '536', '5'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('139', '1952', '107', '5'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('139', '1938', '60', '5'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('139', '1934', '110', '5'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('139', '1930', '80', '5'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('139', '2660', '90', '5'); -- PUP
INSERT INTO `bcnm_loot` VALUES ('139', '1946', '71', '6'); -- BST
INSERT INTO `bcnm_loot` VALUES ('139', '1944', '103', '6'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('139', '1958', '160', '6'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('139', '1954', '36', '6'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('139', '2656', '250', '6'); -- BLU
INSERT INTO `bcnm_loot` VALUES ('139', '2716', '350', '6'); -- SCH
-- F4
INSERT INTO `bcnm_loot` VALUES ('140', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('140', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('140', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('140', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('140', '1952', '533', '4'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('140', '1946', '90', '4'); -- BST
INSERT INTO `bcnm_loot` VALUES ('140', '1938', '133', '4'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('140', '1932', '90', '4'); -- MNK
INSERT INTO `bcnm_loot` VALUES ('140', '1958', '10', '5'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('140', '1954', '133', '5'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('140', '1944', '133', '5'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('140', '1930', '133', '5'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('140', '2660', '33', '5'); -- PUP


-- F5
INSERT INTO `bcnm_loot` VALUES ('141', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('141', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('141', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('141', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('141', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('141', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('141', '1954', '59', '6'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('141', '1930', '294', '6'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('141', '1946', '59', '6'); -- BST
INSERT INTO `bcnm_loot` VALUES ('141', '1934', '78', '6'); --  WHM
INSERT INTO `bcnm_loot` VALUES ('141', '2716', '59', '6'); -- SCH
INSERT INTO `bcnm_loot` VALUES ('141', '1958', '176', '7'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('141', '1938', '59', '7'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('141', '1948', '25', '7'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('141', '1932', '118', '7'); -- MNK
INSERT INTO `bcnm_loot` VALUES ('141', '2656', '294', '7'); -- BLU

-- F6
INSERT INTO `bcnm_loot` VALUES ('142', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('142', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('142', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('142', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('142', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('142', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('142', '1954', '200', '6'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('142', '1958', '400', '6'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('142', '1948', '100', '6'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('142', '1934', '150', '6'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('142', '1932', '50', '7'); -- MNK
INSERT INTO `bcnm_loot` VALUES ('142', '1930', '60', '7'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('142', '1938', '200', '7'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('142', '1944', '60', '7'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('142', '1952', '200', '7'); -- SAM

-- F7
INSERT INTO `bcnm_loot` VALUES ('143', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('143', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('143', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('143', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('143', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('143', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('143', '1948', '36', '6'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('143', '1952', '143', '6'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('143', '1930', '143', '6'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('143', '1958', '214', '6'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('143', '1938', '71', '6'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('143', '2656', '321', '6'); -- BLU
INSERT INTO `bcnm_loot` VALUES ('143', '1875', '100', '7');
INSERT INTO `bcnm_loot` VALUES ('143', '2127', '55', '7'); -- Metal Chip
INSERT INTO `bcnm_loot` VALUES ('143', '1906', '1000', '8'); -- Emerald Chip
-- Temenos_Eastern_Tower --------------------------------------------------------------

-- F1
INSERT INTO `bcnm_loot` VALUES ('144', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('144', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('144', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('144', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('144', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('144', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('144', '1944', '65', '6'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('144', '1936', '97', '6'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('144', '1946', '40', '6'); -- BST
INSERT INTO `bcnm_loot` VALUES ('144', '1942', '95', '6'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('144', '2660', '194', '6'); -- PUP
INSERT INTO `bcnm_loot` VALUES ('144', '2714', '32', '6'); -- DNC
INSERT INTO `bcnm_loot` VALUES ('144', '1950', '161', '6'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('144', '2716', '190', '6'); -- SCH
INSERT INTO `bcnm_loot` VALUES ('144', '2656', '210', '6'); -- BLU
-- F2
INSERT INTO `bcnm_loot` VALUES ('145', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('145', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('145', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('145', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('145', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('145', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('145', '1936', '367', '6'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('145', '1952', '70', '6'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('145', '1950', '40', '6'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('145', '1942', '333', '6'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('145', '1958', '20', '6'); -- SMN 
INSERT INTO `bcnm_loot` VALUES ('145', '1956', '106', '7'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('145', '1938', '33', '7'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('145', '1944', '76', '7'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('145', '1948', '95', '7'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('145', '2658', '67', '7'); -- COR
INSERT INTO `bcnm_loot` VALUES ('145', '1946', '133', '7'); -- BST

-- F3
INSERT INTO `bcnm_loot` VALUES ('146', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('146', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('146', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('146', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('146', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('146', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('146', '1875', '1000', '6');
INSERT INTO `bcnm_loot` VALUES ('146', '1942', '625', '7'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('146', '1944', '102', '7'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('146', '1950', '42', '7'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('146', '1952', '83', '7'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('146', '1946', '50', '7'); -- BST
INSERT INTO `bcnm_loot` VALUES ('146', '1940', '83', '8'); -- THF
INSERT INTO `bcnm_loot` VALUES ('146', '1936', '70', '8'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('146', '1938', '42', '8'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('146', '1948', '42', '8'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('146', '2660', '292', '8'); -- PUP

-- F4
INSERT INTO `bcnm_loot` VALUES ('147', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('147', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('147', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('147', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('147', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('147', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('147', '1950', '417', '6'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('147', '1956', '75', '6'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('147', '1944', '208', '6'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('147', '1940', '167', '6'); -- THF
INSERT INTO `bcnm_loot` VALUES ('147', '1946', '62', '7'); -- BST
INSERT INTO `bcnm_loot` VALUES ('147', '1936', '69', '7'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('147', '2660', '208', '7'); -- PUP
INSERT INTO `bcnm_loot` VALUES ('147', '1952', '42', '7'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('147', '2658', '83', '7'); -- COR

-- F5
INSERT INTO `bcnm_loot` VALUES ('148', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('148', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('148', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('148', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('148', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('148', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('148', '1875', '1000', '6');
INSERT INTO `bcnm_loot` VALUES ('148', '1944', '208', '7'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('148', '1938', '42', '7'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('148', '1946', '36', '7'); -- BST
INSERT INTO `bcnm_loot` VALUES ('148', '1940', '83', '7'); -- THF
INSERT INTO `bcnm_loot` VALUES ('148', '1942', '20', '7'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('148', '1952', '94', '8'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('148', '1956', '42', '8'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('148', '1936', '49', '8'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('148', '1950', '167', '8'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('148', '2714', '458', '8'); -- DNC

-- F6
INSERT INTO `bcnm_loot` VALUES ('149', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('149', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('149', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('149', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('149', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('149', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('149', '1942', '68', '6'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('149', '1948', '74', '6'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('149', '1936', '259', '6'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('149', '1940', '74', '6'); -- THF
INSERT INTO `bcnm_loot` VALUES ('149', '1956', '74', '6'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('149', '1950', '62', '6'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('149', '2656', '150', '7'); -- BLU
INSERT INTO `bcnm_loot` VALUES ('149', '1938', '76', '7'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('149', '1952', '53', '7'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('149', '2658', '111', '7'); -- COR
INSERT INTO `bcnm_loot` VALUES ('149', '2714', '370', '7'); -- DNC
INSERT INTO `bcnm_loot` VALUES ('149', '1946', '333', '7'); -- BST

-- F7
INSERT INTO `bcnm_loot` VALUES ('150', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('150', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('150', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('150', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('150', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('150', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('150', '1875', '1000', '6');
INSERT INTO `bcnm_loot` VALUES ('150', '1942', '38', '7'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('150', '1950', '67', '7'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('150', '1944', '100', '7'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('150', '1936', '233', '7'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('150', '1946', '80', '7'); -- BST
INSERT INTO `bcnm_loot` VALUES ('150', '2660', '333', '7'); -- PUP
INSERT INTO `bcnm_loot` VALUES ('150', '2714', '67', '7'); -- DNC 
INSERT INTO `bcnm_loot` VALUES ('150', '1875', '100', '8');
INSERT INTO `bcnm_loot` VALUES ('150', '2127', '55', '8'); -- Metal Chip
INSERT INTO `bcnm_loot` VALUES ('150', '1905', '1000', '9'); -- Scarlet Chip,

-- Central_Temenos_1st_Floor --------------------------------------------------------------
INSERT INTO `bcnm_loot` VALUES ('151', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('151', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('151', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('151', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('151', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('151', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('151', '1875', '1000', '6');
INSERT INTO `bcnm_loot` VALUES ('151', '1930', '265', '7'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('151', '1938', '118', '7'); -- RDM
INSERT INTO `bcnm_loot` VALUES ('151', '1948', '147', '7'); -- BRD
INSERT INTO `bcnm_loot` VALUES ('151', '1958', '147', '7'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('151', '1952', '118', '7'); -- SAM
INSERT INTO `bcnm_loot` VALUES ('151', '2656', '235', '7'); -- BLU
INSERT INTO `bcnm_loot` VALUES ('151', '1986', '1000', '8'); -- Orchid Chip

-- Central_Temenos_2nd_Floor --------------------------------------------------------------
INSERT INTO `bcnm_loot` VALUES ('152', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('152', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('152', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('152', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('152', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('152', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('152', '1875', '1000', '6');
INSERT INTO `bcnm_loot` VALUES ('152', '1944', '250', '7'); -- DRK
INSERT INTO `bcnm_loot` VALUES ('152', '1936', '94', '7'); -- BLM
INSERT INTO `bcnm_loot` VALUES ('152', '1950', '63', '7'); -- RNG
INSERT INTO `bcnm_loot` VALUES ('152', '1942', '125', '7'); -- PLD
INSERT INTO `bcnm_loot` VALUES ('152', '1946', '63', '7'); -- BST
INSERT INTO `bcnm_loot` VALUES ('152', '2660', '281', '7'); -- PUP
INSERT INTO `bcnm_loot` VALUES ('152', '2714', '125', '7'); -- DNC
INSERT INTO `bcnm_loot` VALUES ('152', '1908', '1000', '8'); -- Cerulean Chip

-- Central_Temenos_3rd_Floor --------------------------------------------------------------
INSERT INTO `bcnm_loot` VALUES ('153', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('153', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('153', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('153', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('153', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('153', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('153', '1875', '1000', '6');
INSERT INTO `bcnm_loot` VALUES ('153', '1934', '53', '7'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('153', '1940', '132', '7'); -- THF
INSERT INTO `bcnm_loot` VALUES ('153', '1954', '105', '7'); -- NIN
INSERT INTO `bcnm_loot` VALUES ('153', '1932', '211', '7'); -- MNK 
INSERT INTO `bcnm_loot` VALUES ('153', '1956', '211', '7'); -- DRG
INSERT INTO `bcnm_loot` VALUES ('153', '1930', '100', '7'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('153', '2658', '211', '7'); -- COR
INSERT INTO `bcnm_loot` VALUES ('153', '2716', '105', '7'); -- SCH
INSERT INTO `bcnm_loot` VALUES ('153', '1907', '1000', '8'); -- Silver Chip
-- Central_Temenos_4th_Floor --------------------------------------------------------------
INSERT INTO `bcnm_loot` VALUES ('154', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('154', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('154', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('154', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('154', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('154', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('154', '1875', '1000', '6');
INSERT INTO `bcnm_loot` VALUES ('154', '1920', '659', '7'); -- Ultima's Cerebrum 
INSERT INTO `bcnm_loot` VALUES ('154', '1924', '394', '7'); -- Ultima's Tail
INSERT INTO `bcnm_loot` VALUES ('154', '1923', '388', '7'); -- ultimas-leg
INSERT INTO `bcnm_loot` VALUES ('154', '1922', '404', '7'); -- Ultima's Claw
INSERT INTO `bcnm_loot` VALUES ('154', '1924', '394', '8'); -- Ultima's Tail
INSERT INTO `bcnm_loot` VALUES ('154', '1922', '402', '8'); -- Ultima's Claw
INSERT INTO `bcnm_loot` VALUES ('154', '1920', '659', '8'); -- Ultima's Cerebrum 
INSERT INTO `bcnm_loot` VALUES ('154', '1923', '383', '8'); -- ultimas-leg
INSERT INTO `bcnm_loot` VALUES ('154', '1921', '265', '9'); -- Ultima's Heart
INSERT INTO `bcnm_loot` VALUES ('154', '1875', '100', '9');

INSERT INTO `bcnm_loot` VALUES ('155', '1875', '1000', '0');
INSERT INTO `bcnm_loot` VALUES ('155', '1875', '1000', '1');
INSERT INTO `bcnm_loot` VALUES ('155', '1875', '1000', '2');
INSERT INTO `bcnm_loot` VALUES ('155', '1875', '1000', '3');
INSERT INTO `bcnm_loot` VALUES ('155', '1875', '1000', '4');
INSERT INTO `bcnm_loot` VALUES ('155', '1875', '1000', '5');
INSERT INTO `bcnm_loot` VALUES ('155', '1934', '200', '6'); -- WHM
INSERT INTO `bcnm_loot` VALUES ('155', '1930', '200', '6'); -- WAR
INSERT INTO `bcnm_loot` VALUES ('155', '1958', '200', '6'); -- SMN
INSERT INTO `bcnm_loot` VALUES ('155', '2658', '400', '6'); -- COR
INSERT INTO `bcnm_loot` VALUES ('155', '1940', '200', '6'); -- THF

-- BCNM Amphibian Assualt
INSERT INTO `bcnm_loot` VALUES ('156', '13155', '100', '0');
INSERT INTO `bcnm_loot` VALUES ('156', '13152', '100', '0');
INSERT INTO `bcnm_loot` VALUES ('156', '13150', '100', '0');
INSERT INTO `bcnm_loot` VALUES ('156', '13160', '100', '0');
INSERT INTO `bcnm_loot` VALUES ('156', '13156', '250', '1');
INSERT INTO `bcnm_loot` VALUES ('156', '13148', '250', '1');
INSERT INTO `bcnm_loot` VALUES ('156', '13151', '250', '1');
INSERT INTO `bcnm_loot` VALUES ('156', '13154', '250', '1');
INSERT INTO `bcnm_loot` VALUES ('156', '13158', '250', '1');
INSERT INTO `bcnm_loot` VALUES ('156', '4896', '48', '2');
INSERT INTO `bcnm_loot` VALUES ('156', '4874', '48', '2');
INSERT INTO `bcnm_loot` VALUES ('156', '4751', '143', '2');
INSERT INTO `bcnm_loot` VALUES ('156', '4714', '119', '2');
INSERT INTO `bcnm_loot` VALUES ('156', '4621', '150', '2');
INSERT INTO `bcnm_loot` VALUES ('156', '4175', '77', '3');
INSERT INTO `bcnm_loot` VALUES ('156', '4173', '154', '3');
INSERT INTO `bcnm_loot` VALUES ('156', '1260', '48', '4');
INSERT INTO `bcnm_loot` VALUES ('156', '1257', '48', '4');
INSERT INTO `bcnm_loot` VALUES ('156', '1256', '48', '4');
INSERT INTO `bcnm_loot` VALUES ('156', '1259', '48', '4');
INSERT INTO `bcnm_loot` VALUES ('156', '1261', '48', '4');
INSERT INTO `bcnm_loot` VALUES ('156', '1255', '48', '4');
INSERT INTO `bcnm_loot` VALUES ('156', '1262', '48', '4');
INSERT INTO `bcnm_loot` VALUES ('156', '1258', '48', '4');
INSERT INTO `bcnm_loot` VALUES ('156', '887', '150', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '837', '10', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '751', '850', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '810', '50', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '797', '50', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '803', '50', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '784', '50', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '791', '50', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '802', '50', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '652', '100', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '702', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '771', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '769', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '776', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '772', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '773', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '801', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '775', '30', '5');
INSERT INTO `bcnm_loot` VALUES ('156', '774', '30', '5');

-- ENM Like the Wind
INSERT INTO `bcnm_loot` VALUES ('179','1763','30','1'); 
INSERT INTO `bcnm_loot` VALUES ('179','1769','30','1'); 
INSERT INTO `bcnm_loot` VALUES ('179','1764','30','1');
INSERT INTO `bcnm_loot` VALUES ('179','1842','100','0');
INSERT INTO `bcnm_loot` VALUES ('179','17946','100','2');
INSERT INTO `bcnm_loot` VALUES ('179','18358','100','2');
INSERT INTO `bcnm_loot` VALUES ('179','16976','100','2');
INSERT INTO `bcnm_loot` VALUES ('179','4990','230','2');
INSERT INTO `bcnm_loot` VALUES ('179','17946','100','3');
INSERT INTO `bcnm_loot` VALUES ('179','18358','100','3');
INSERT INTO `bcnm_loot` VALUES ('179','16976','100','3');
INSERT INTO `bcnm_loot` VALUES ('179','4990','230','3');

-- ENM Brothers
INSERT INTO `bcnm_loot` VALUES ('180','1767','271','0');
INSERT INTO `bcnm_loot` VALUES ('180','1762','340','0');
INSERT INTO `bcnm_loot` VALUES ('180','1771','330','0');
INSERT INTO `bcnm_loot` VALUES ('180','1842','44','0');
INSERT INTO `bcnm_loot` VALUES ('180','15302','123','1');
INSERT INTO `bcnm_loot` VALUES ('180','17277','163','1');
INSERT INTO `bcnm_loot` VALUES ('180','17707','167','1');
INSERT INTO `bcnm_loot` VALUES ('180','18098','148','1');
INSERT INTO `bcnm_loot` VALUES ('180','4748','281','1');
INSERT INTO `bcnm_loot` VALUES ('180','15302','128','2');
INSERT INTO `bcnm_loot` VALUES ('180','17277','163','2');
INSERT INTO `bcnm_loot` VALUES ('180','17707','167','2');
INSERT INTO `bcnm_loot` VALUES ('180','18098','153','2');

-- Batch 3 (Patch 32): Missing retail BCNM/ENM/KSNM loot tables (exact weights from LSB ee1f794)
-- #1 Horlais_Peak: tails_of_woe (lootDropId 1)
INSERT INTO `bcnm_loot` VALUES ('1', '13238', '5000', '0'); -- DRUIDS_ROPE
INSERT INTO `bcnm_loot` VALUES ('1', '748', '250', '0'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1', '749', '250', '0'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1', '775', '250', '0'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '770', '250', '0'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '772', '250', '0'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '774', '250', '0'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '769', '250', '0'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '773', '250', '0'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '776', '250', '0'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '771', '250', '0'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '811', '250', '0'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('1', '793', '250', '0'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('1', '790', '250', '0'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('1', '808', '250', '0'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('1', '792', '250', '0'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('1', '788', '250', '0'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('1', '815', '250', '0'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('1', '798', '250', '0'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('1', '699', '250', '0'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('1', '4174', '250', '0'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('1', '13554', '5000', '1'); -- AEGIS_RING
INSERT INTO `bcnm_loot` VALUES ('1', '748', '250', '1'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1', '749', '250', '1'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1', '775', '250', '1'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '770', '250', '1'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '772', '250', '1'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '774', '250', '1'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '769', '250', '1'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '773', '250', '1'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '776', '250', '1'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '771', '250', '1'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '811', '250', '1'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('1', '793', '250', '1'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('1', '790', '250', '1'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('1', '808', '250', '1'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('1', '792', '250', '1'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('1', '788', '250', '1'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('1', '815', '250', '1'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('1', '798', '250', '1'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('1', '699', '250', '1'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('1', '4172', '250', '1'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('1', '13553', '5000', '2'); -- BLITZ_RING
INSERT INTO `bcnm_loot` VALUES ('1', '748', '250', '2'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1', '749', '250', '2'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1', '775', '250', '2'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '770', '250', '2'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '772', '250', '2'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '774', '250', '2'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '769', '250', '2'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '773', '250', '2'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '776', '250', '2'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '771', '250', '2'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '811', '250', '2'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('1', '793', '250', '2'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('1', '790', '250', '2'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('1', '808', '250', '2'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('1', '792', '250', '2'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('1', '788', '250', '2'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('1', '815', '250', '2'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('1', '798', '250', '2'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('1', '701', '250', '2'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('1', '699', '250', '2'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('1', '13625', '5000', '3'); -- TUNDRA_MANTLE
INSERT INTO `bcnm_loot` VALUES ('1', '748', '250', '3'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1', '749', '250', '3'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1', '775', '250', '3'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '770', '250', '3'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '772', '250', '3'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '774', '250', '3'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '769', '250', '3'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '773', '250', '3'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '776', '250', '3'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '771', '250', '3'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('1', '811', '250', '3'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('1', '793', '250', '3'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('1', '790', '250', '3'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('1', '808', '250', '3'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('1', '792', '250', '3'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('1', '788', '250', '3'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('1', '815', '250', '3'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('1', '798', '250', '3'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('1', '701', '250', '3'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('1', '699', '250', '3'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('1', '4858', '500', '4'); -- SCROLL_OF_ICE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('1', '4717', '3000', '4'); -- SCROLL_OF_REFRESH
INSERT INTO `bcnm_loot` VALUES ('1', '4947', '1500', '4'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('1', '4896', '1500', '4'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('1', '4874', '500', '4'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('1', '4751', '1500', '4'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('1', '4714', '1500', '4'); -- SCROLL_OF_PHALANX
INSERT INTO `bcnm_loot` VALUES ('1', '4858', '500', '5'); -- SCROLL_OF_ICE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('1', '4717', '3000', '5'); -- SCROLL_OF_REFRESH
INSERT INTO `bcnm_loot` VALUES ('1', '4947', '1500', '5'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('1', '4896', '1500', '5'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('1', '4874', '500', '5'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('1', '4751', '1500', '5'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('1', '4714', '1500', '5'); -- SCROLL_OF_PHALANX
-- #2 Horlais_Peak: dismemberment_brigade (lootDropId 2)
INSERT INTO `bcnm_loot` VALUES ('2', '16684', '2500', '0'); -- KABRAKANS_AXE
INSERT INTO `bcnm_loot` VALUES ('2', '17190', '2500', '0'); -- SARNGA
INSERT INTO `bcnm_loot` VALUES ('2', '17648', '2500', '0'); -- DRAGVANDIL
INSERT INTO `bcnm_loot` VALUES ('2', '17379', '2500', '0'); -- HAMELIN_FLUTE
INSERT INTO `bcnm_loot` VALUES ('2', '791', '400', '1'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('2', '801', '400', '1'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('2', '810', '400', '1'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('2', '784', '400', '1'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('2', '802', '400', '1'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('2', '797', '400', '1'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('2', '803', '400', '1'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('2', '805', '400', '1'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('2', '775', '400', '1'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '770', '400', '1'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '772', '400', '1'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '774', '400', '1'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '769', '400', '1'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '773', '400', '1'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '776', '400', '1'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '771', '400', '1'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '702', '400', '1'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '701', '400', '1'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '700', '400', '1'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '654', '400', '1'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '745', '400', '1'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '653', '400', '1'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '652', '400', '1'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '902', '400', '1'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('2', '887', '400', '1'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('2', '13403', '4000', '2'); -- ASSAULT_EARRING
INSERT INTO `bcnm_loot` VALUES ('2', '13555', '4000', '2'); -- PEACE_RING
INSERT INTO `bcnm_loot` VALUES ('2', '13128', '2000', '2'); -- SPECTACLES
INSERT INTO `bcnm_loot` VALUES ('2', '791', '400', '3'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('2', '801', '400', '3'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('2', '810', '400', '3'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('2', '784', '400', '3'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('2', '802', '400', '3'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('2', '797', '400', '3'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('2', '803', '400', '3'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('2', '805', '400', '3'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('2', '775', '400', '3'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '770', '400', '3'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '772', '400', '3'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '774', '400', '3'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '769', '400', '3'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '773', '400', '3'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '776', '400', '3'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '771', '400', '3'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '702', '400', '3'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '700', '400', '3'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '654', '400', '3'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '745', '400', '3'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '653', '400', '3'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '652', '400', '3'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '902', '400', '3'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('2', '887', '400', '3'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('2', '4173', '400', '3'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('2', '791', '400', '4'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('2', '801', '400', '4'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('2', '810', '400', '4'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('2', '784', '400', '4'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('2', '802', '400', '4'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('2', '797', '400', '4'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('2', '803', '400', '4'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('2', '805', '400', '4'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('2', '775', '400', '4'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '770', '400', '4'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '772', '400', '4'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '774', '400', '4'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '769', '400', '4'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '773', '400', '4'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '776', '400', '4'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '771', '400', '4'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '702', '400', '4'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '700', '400', '4'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '654', '400', '4'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '745', '400', '4'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '653', '400', '4'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '652', '400', '4'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '902', '400', '4'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('2', '887', '400', '4'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('2', '4175', '400', '4'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('2', '791', '400', '5'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('2', '801', '400', '5'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('2', '810', '400', '5'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('2', '784', '400', '5'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('2', '802', '400', '5'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('2', '797', '400', '5'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('2', '803', '400', '5'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('2', '805', '400', '5'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('2', '775', '400', '5'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '770', '400', '5'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '772', '400', '5'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '774', '400', '5'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '769', '400', '5'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '773', '400', '5'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '776', '400', '5'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '771', '400', '5'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('2', '701', '400', '5'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '702', '400', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '700', '400', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('2', '654', '400', '5'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '745', '400', '5'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '653', '400', '5'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '652', '400', '5'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('2', '902', '400', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('2', '887', '400', '5'); -- CORAL_FRAGMENT
-- #8 Horlais_Peak: carapace_combatants (lootDropId 8)
INSERT INTO `bcnm_loot` VALUES ('8', '889', '10000', '0'); -- BEETLE_SHELL
INSERT INTO `bcnm_loot` VALUES ('8', '0', '5000', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('8', '894', '5000', '1'); -- BEETLE_JAW
INSERT INTO `bcnm_loot` VALUES ('8', '0', '5000', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('8', '894', '5000', '2'); -- BEETLE_JAW
INSERT INTO `bcnm_loot` VALUES ('8', '15285', '500', '3'); -- AVATAR_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15271', '500', '3'); -- AXE_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15272', '500', '3'); -- CESTUS_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15276', '500', '3'); -- DAGGER_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15281', '500', '3'); -- GUN_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15282', '500', '3'); -- KATANA_OBI
INSERT INTO `bcnm_loot` VALUES ('8', '15284', '500', '3'); -- LANCE_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15273', '500', '3'); -- MACE_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15279', '500', '3'); -- PICK_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15275', '500', '3'); -- RAPIER_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15283', '500', '3'); -- SARASHI
INSERT INTO `bcnm_loot` VALUES ('8', '15278', '500', '3'); -- SCYTHE_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15277', '500', '3'); -- SHIELD_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15280', '500', '3'); -- SONG_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '15274', '500', '3'); -- STAFF_BELT
INSERT INTO `bcnm_loot` VALUES ('8', '643', '200', '3'); -- CHUNK_OF_IRON_ORE
INSERT INTO `bcnm_loot` VALUES ('8', '736', '200', '3'); -- CHUNK_OF_SILVER_ORE
INSERT INTO `bcnm_loot` VALUES ('8', '644', '200', '3'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('8', '645', '200', '3'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('8', '651', '200', '3'); -- IRON_INGOT
INSERT INTO `bcnm_loot` VALUES ('8', '652', '200', '3'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('8', '744', '200', '3'); -- SILVER_INGOT
INSERT INTO `bcnm_loot` VALUES ('8', '653', '200', '3'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('8', '694', '200', '3'); -- CHESTNUT_LOG
INSERT INTO `bcnm_loot` VALUES ('8', '690', '200', '3'); -- ELM_LOG
INSERT INTO `bcnm_loot` VALUES ('8', '807', '50', '3'); -- SARDONYX
INSERT INTO `bcnm_loot` VALUES ('8', '814', '50', '3'); -- AMBER_STONE
INSERT INTO `bcnm_loot` VALUES ('8', '795', '50', '3'); -- LAPIS_LAZULI
INSERT INTO `bcnm_loot` VALUES ('8', '806', '50', '3'); -- TOURMALINE
INSERT INTO `bcnm_loot` VALUES ('8', '809', '50', '3'); -- CLEAR_TOPAZ
INSERT INTO `bcnm_loot` VALUES ('8', '800', '50', '3'); -- AMETHYST
INSERT INTO `bcnm_loot` VALUES ('8', '796', '50', '3'); -- LIGHT_OPAL
INSERT INTO `bcnm_loot` VALUES ('8', '799', '50', '3'); -- ONYX
INSERT INTO `bcnm_loot` VALUES ('8', '4132', '100', '3'); -- HI_ETHER
INSERT INTO `bcnm_loot` VALUES ('8', '14735', '500', '4'); -- ASHIGARU_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '14734', '500', '4'); -- BEATERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '14730', '500', '4'); -- ESQUIRES_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '14736', '500', '4'); -- GENIN_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '13437', '500', '4'); -- HEALERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '14731', '500', '4'); -- KILLER_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '14738', '500', '4'); -- MAGICIANS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '13435', '500', '4'); -- MERCENARYS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '14729', '500', '4'); -- PILFERERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '14733', '500', '4'); -- SINGERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '14732', '500', '4'); -- TRIMMERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '13439', '500', '4'); -- WARLOCKS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '13438', '500', '4'); -- WIZARDS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '13436', '500', '4'); -- WRESTLERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '14737', '500', '4'); -- WYVERN_EARRING
INSERT INTO `bcnm_loot` VALUES ('8', '643', '200', '4'); -- CHUNK_OF_IRON_ORE
INSERT INTO `bcnm_loot` VALUES ('8', '736', '200', '4'); -- CHUNK_OF_SILVER_ORE
INSERT INTO `bcnm_loot` VALUES ('8', '644', '200', '4'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('8', '645', '200', '4'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('8', '651', '200', '4'); -- IRON_INGOT
INSERT INTO `bcnm_loot` VALUES ('8', '652', '200', '4'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('8', '744', '200', '4'); -- SILVER_INGOT
INSERT INTO `bcnm_loot` VALUES ('8', '653', '200', '4'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('8', '694', '200', '4'); -- CHESTNUT_LOG
INSERT INTO `bcnm_loot` VALUES ('8', '690', '200', '4'); -- ELM_LOG
INSERT INTO `bcnm_loot` VALUES ('8', '807', '50', '4'); -- SARDONYX
INSERT INTO `bcnm_loot` VALUES ('8', '814', '50', '4'); -- AMBER_STONE
INSERT INTO `bcnm_loot` VALUES ('8', '795', '50', '4'); -- LAPIS_LAZULI
INSERT INTO `bcnm_loot` VALUES ('8', '806', '50', '4'); -- TOURMALINE
INSERT INTO `bcnm_loot` VALUES ('8', '809', '50', '4'); -- CLEAR_TOPAZ
INSERT INTO `bcnm_loot` VALUES ('8', '800', '50', '4'); -- AMETHYST
INSERT INTO `bcnm_loot` VALUES ('8', '796', '50', '4'); -- LIGHT_OPAL
INSERT INTO `bcnm_loot` VALUES ('8', '799', '50', '4'); -- ONYX
INSERT INTO `bcnm_loot` VALUES ('8', '4132', '100', '4'); -- HI_ETHER
INSERT INTO `bcnm_loot` VALUES ('8', '17873', '4500', '5'); -- JUG_OF_SCARLET_SAP
INSERT INTO `bcnm_loot` VALUES ('8', '4877', '900', '5'); -- SCROLL_OF_ABSORB_AGI
INSERT INTO `bcnm_loot` VALUES ('8', '4878', '900', '5'); -- SCROLL_OF_ABSORB_INT
INSERT INTO `bcnm_loot` VALUES ('8', '4753', '900', '5'); -- SCROLL_OF_FIRE_II
INSERT INTO `bcnm_loot` VALUES ('8', '4751', '450', '5'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('8', '4947', '450', '5'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('8', '4868', '450', '5'); -- SCROLL_OF_DISPEL
INSERT INTO `bcnm_loot` VALUES ('8', '5070', '950', '5'); -- SCROLL_OF_MAGIC_FINALE
INSERT INTO `bcnm_loot` VALUES ('8', '4116', '500', '5'); -- HI_POTION
-- #9 Horlais_Peak: shooting_fish (lootDropId 9)
INSERT INTO `bcnm_loot` VALUES ('9', '749', '2000', '0'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('9', '775', '250', '0'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '774', '250', '0'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '776', '250', '0'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '772', '250', '0'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '771', '250', '0'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '770', '250', '0'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '769', '250', '0'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '773', '250', '0'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '17202', '750', '0'); -- PLATOON_BOW
INSERT INTO `bcnm_loot` VALUES ('9', '17462', '750', '0'); -- PLATOON_MACE
INSERT INTO `bcnm_loot` VALUES ('9', '18171', '750', '0'); -- PLATOON_DISC
INSERT INTO `bcnm_loot` VALUES ('9', '17271', '750', '0'); -- PLATOON_GUN
INSERT INTO `bcnm_loot` VALUES ('9', '17519', '750', '0'); -- PLATOON_CESTI
INSERT INTO `bcnm_loot` VALUES ('9', '18209', '750', '0'); -- PLATOON_CUTTER
INSERT INTO `bcnm_loot` VALUES ('9', '17692', '750', '0'); -- PLATOON_SPATHA
INSERT INTO `bcnm_loot` VALUES ('9', '18045', '750', '0'); -- PLATOON_ZAGHNAL
INSERT INTO `bcnm_loot` VALUES ('9', '749', '2000', '1'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('9', '775', '250', '1'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '774', '250', '1'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '776', '250', '1'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '772', '250', '1'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '771', '250', '1'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '770', '250', '1'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '769', '250', '1'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '773', '250', '1'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('9', '17202', '750', '1'); -- PLATOON_BOW
INSERT INTO `bcnm_loot` VALUES ('9', '17462', '750', '1'); -- PLATOON_MACE
INSERT INTO `bcnm_loot` VALUES ('9', '18171', '750', '1'); -- PLATOON_DISC
INSERT INTO `bcnm_loot` VALUES ('9', '17271', '750', '1'); -- PLATOON_GUN
INSERT INTO `bcnm_loot` VALUES ('9', '17519', '750', '1'); -- PLATOON_CESTI
INSERT INTO `bcnm_loot` VALUES ('9', '18209', '750', '1'); -- PLATOON_CUTTER
INSERT INTO `bcnm_loot` VALUES ('9', '17692', '750', '1'); -- PLATOON_SPATHA
INSERT INTO `bcnm_loot` VALUES ('9', '18045', '750', '1'); -- PLATOON_ZAGHNAL
INSERT INTO `bcnm_loot` VALUES ('9', '4484', '10000', '2'); -- SHALL_SHELL
INSERT INTO `bcnm_loot` VALUES ('9', '0', '5000', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('9', '4484', '2500', '3'); -- SHALL_SHELL
INSERT INTO `bcnm_loot` VALUES ('9', '868', '2500', '3'); -- HANDFUL_OF_PUGIL_SCALES
INSERT INTO `bcnm_loot` VALUES ('9', '4857', '3500', '4'); -- SCROLL_OF_BLAZE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('9', '4984', '3500', '4'); -- SCROLL_OF_HORDE_LULLABY
INSERT INTO `bcnm_loot` VALUES ('9', '4900', '2500', '4'); -- THUNDER_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('9', '4869', '500', '4'); -- SCROLL_OF_WARP
INSERT INTO `bcnm_loot` VALUES ('9', '1601', '10000', '5'); -- MANNEQUIN_HEAD
INSERT INTO `bcnm_loot` VALUES ('9', '0', '9500', '6'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('9', '1602', '500', '6'); -- MANNEQUIN_BODY
-- #13 Horlais_Peak: eye_of_the_tiger (lootDropId 13)
INSERT INTO `bcnm_loot` VALUES ('13', '884', '10000', '0'); -- BLACK_TIGER_FANG
INSERT INTO `bcnm_loot` VALUES ('13', '884', '10000', '1'); -- BLACK_TIGER_FANG
INSERT INTO `bcnm_loot` VALUES ('13', '0', '4000', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('13', '5152', '2000', '2'); -- SLICE_OF_BUFFALO_MEAT
INSERT INTO `bcnm_loot` VALUES ('13', '4272', '2000', '2'); -- SLICE_OF_DRAGON_MEAT
INSERT INTO `bcnm_loot` VALUES ('13', '4377', '2000', '2'); -- SLICE_OF_COEURL_MEAT
INSERT INTO `bcnm_loot` VALUES ('13', '0', '7000', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('13', '1012', '3000', '3'); -- NUE_FANG
INSERT INTO `bcnm_loot` VALUES ('13', '15148', '620', '4'); -- MANA_CIRCLET
INSERT INTO `bcnm_loot` VALUES ('13', '15149', '620', '4'); -- RIVAL_RIBBON
INSERT INTO `bcnm_loot` VALUES ('13', '15150', '620', '4'); -- SHOCK_MASK
INSERT INTO `bcnm_loot` VALUES ('13', '15151', '620', '4'); -- SUPER_RIBBON
INSERT INTO `bcnm_loot` VALUES ('13', '14842', '620', '4'); -- IVORY_MITTS
INSERT INTO `bcnm_loot` VALUES ('13', '14844', '620', '4'); -- RUSH_GLOVES
INSERT INTO `bcnm_loot` VALUES ('13', '14845', '620', '4'); -- SLY_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('13', '14843', '620', '4'); -- SPIKED_FINGER_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('13', '13677', '620', '4'); -- ESOTERIC_MANTLE
INSERT INTO `bcnm_loot` VALUES ('13', '13676', '620', '4'); -- HEAVY_MANTLE
INSERT INTO `bcnm_loot` VALUES ('13', '13678', '620', '4'); -- SNIPERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('13', '13679', '620', '4'); -- TEMPLARS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('13', '13169', '620', '4'); -- BENIGN_NECKLACE
INSERT INTO `bcnm_loot` VALUES ('13', '13166', '620', '4'); -- HATEFUL_COLLAR
INSERT INTO `bcnm_loot` VALUES ('13', '13168', '620', '4'); -- INTELLECT_TORQUE
INSERT INTO `bcnm_loot` VALUES ('13', '13167', '620', '4'); -- STORM_GORGET
INSERT INTO `bcnm_loot` VALUES ('13', '15148', '620', '5'); -- MANA_CIRCLET
INSERT INTO `bcnm_loot` VALUES ('13', '15149', '620', '5'); -- RIVAL_RIBBON
INSERT INTO `bcnm_loot` VALUES ('13', '15150', '620', '5'); -- SHOCK_MASK
INSERT INTO `bcnm_loot` VALUES ('13', '15151', '620', '5'); -- SUPER_RIBBON
INSERT INTO `bcnm_loot` VALUES ('13', '14842', '620', '5'); -- IVORY_MITTS
INSERT INTO `bcnm_loot` VALUES ('13', '14844', '620', '5'); -- RUSH_GLOVES
INSERT INTO `bcnm_loot` VALUES ('13', '14845', '620', '5'); -- SLY_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('13', '14843', '620', '5'); -- SPIKED_FINGER_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('13', '13677', '620', '5'); -- ESOTERIC_MANTLE
INSERT INTO `bcnm_loot` VALUES ('13', '13676', '620', '5'); -- HEAVY_MANTLE
INSERT INTO `bcnm_loot` VALUES ('13', '13678', '620', '5'); -- SNIPERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('13', '13679', '620', '5'); -- TEMPLARS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('13', '13169', '620', '5'); -- BENIGN_NECKLACE
INSERT INTO `bcnm_loot` VALUES ('13', '13166', '620', '5'); -- HATEFUL_COLLAR
INSERT INTO `bcnm_loot` VALUES ('13', '13168', '620', '5'); -- INTELLECT_TORQUE
INSERT INTO `bcnm_loot` VALUES ('13', '13167', '620', '5'); -- STORM_GORGET
INSERT INTO `bcnm_loot` VALUES ('13', '700', '400', '6'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('13', '702', '400', '6'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('13', '703', '400', '6'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('13', '644', '400', '6'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('13', '737', '400', '6'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('13', '645', '400', '6'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('13', '738', '400', '6'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('13', '653', '400', '6'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('13', '745', '400', '6'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('13', '654', '400', '6'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('13', '746', '400', '6'); -- PLATINUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('13', '895', '400', '6'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('13', '887', '400', '6'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('13', '902', '400', '6'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('13', '866', '400', '6'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('13', '859', '400', '6'); -- RAM_SKIN
INSERT INTO `bcnm_loot` VALUES ('13', '1116', '400', '6'); -- MANTICORE_HIDE
INSERT INTO `bcnm_loot` VALUES ('13', '1122', '400', '6'); -- WYVERN_SKIN
INSERT INTO `bcnm_loot` VALUES ('13', '4814', '400', '6'); -- SCROLL_OF_FREEZE
INSERT INTO `bcnm_loot` VALUES ('13', '4818', '400', '6'); -- SCROLL_OF_QUAKE
INSERT INTO `bcnm_loot` VALUES ('13', '4621', '400', '6'); -- SCROLL_OF_RAISE_II
INSERT INTO `bcnm_loot` VALUES ('13', '4719', '400', '6'); -- SCROLL_OF_REGEN_III
INSERT INTO `bcnm_loot` VALUES ('13', '4896', '400', '6'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('13', '4902', '400', '6'); -- LIGHT_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('13', '4172', '200', '6'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('13', '4174', '200', '6'); -- VILE_ELIXIR
-- #14 Horlais_Peak: shots_in_the_dark (lootDropId 1014)
INSERT INTO `bcnm_loot` VALUES ('1014', '14661', '5000', '0'); -- TELEPORT_RING_HOLLA
INSERT INTO `bcnm_loot` VALUES ('1014', '14664', '5000', '0'); -- TELEPORT_RING_VAHZL
INSERT INTO `bcnm_loot` VALUES ('1014', '13687', '6500', '1'); -- SAPIENT_CAPE
INSERT INTO `bcnm_loot` VALUES ('1014', '14870', '3500', '1'); -- TRAINERS_WRISTBANDS
INSERT INTO `bcnm_loot` VALUES ('1014', '749', '6000', '2'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '748', '3000', '2'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '751', '1000', '2'); -- PLATINUM_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '749', '6000', '3'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '748', '3000', '3'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '751', '1000', '3'); -- PLATINUM_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '749', '6000', '4'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '748', '3000', '4'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '751', '1000', '4'); -- PLATINUM_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '749', '6000', '5'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '748', '3000', '5'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '751', '1000', '5'); -- PLATINUM_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('1014', '769', '400', '6'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('1014', '771', '400', '6'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('1014', '770', '400', '6'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1014', '772', '400', '6'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('1014', '773', '400', '6'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('1014', '774', '400', '6'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1014', '776', '400', '6'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1014', '775', '400', '6'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('1014', '791', '400', '6'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('1014', '801', '400', '6'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('1014', '810', '400', '6'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('1014', '784', '400', '6'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('1014', '802', '400', '6'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('1014', '797', '400', '6'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('1014', '803', '400', '6'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('1014', '805', '400', '6'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('1014', '700', '400', '6'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('1014', '702', '400', '6'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('1014', '652', '400', '6'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('1014', '653', '400', '6'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('1014', '745', '400', '6'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('1014', '654', '400', '6'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('1014', '4173', '600', '6'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('1014', '4175', '600', '6'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('1014', '4224', '10000', '7'); -- DEMON_QUIVER
INSERT INTO `bcnm_loot` VALUES ('1014', '4224', '10000', '8'); -- DEMON_QUIVER
INSERT INTO `bcnm_loot` VALUES ('1014', '4224', '10000', '9'); -- DEMON_QUIVER
-- #16 Horlais_Peak: todays_horoscope (lootDropId 1016)
INSERT INTO `bcnm_loot` VALUES ('1016', '18097', '2500', '0'); -- GONDO_SHIZUNORI
INSERT INTO `bcnm_loot` VALUES ('1016', '18217', '2500', '0'); -- RAMPAGER
INSERT INTO `bcnm_loot` VALUES ('1016', '17944', '2500', '0'); -- RETRIBUTOR
INSERT INTO `bcnm_loot` VALUES ('1016', '18053', '2500', '0'); -- GRAVEDIGGER
INSERT INTO `bcnm_loot` VALUES ('1016', '911', '3000', '1'); -- RAMPAGING_HORN
INSERT INTO `bcnm_loot` VALUES ('1016', '910', '3000', '1'); -- LUMBERING_HORN
INSERT INTO `bcnm_loot` VALUES ('1016', '19027', '1000', '1'); -- CLAYMORE_GRIP
INSERT INTO `bcnm_loot` VALUES ('1016', '19025', '1000', '1'); -- POLE_GRIP
INSERT INTO `bcnm_loot` VALUES ('1016', '19024', '2000', '1'); -- SWORD_STRAP
INSERT INTO `bcnm_loot` VALUES ('1016', '655', '2500', '2'); -- ADAMAN_INGOT
INSERT INTO `bcnm_loot` VALUES ('1016', '747', '2500', '2'); -- ORICHALCUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('1016', '13693', '5000', '2'); -- ARIES_MANTLE
INSERT INTO `bcnm_loot` VALUES ('1016', '15295', '2500', '3'); -- HIERARCH_BELT
INSERT INTO `bcnm_loot` VALUES ('1016', '12407', '2500', '3'); -- PALMERINS_SHIELD
INSERT INTO `bcnm_loot` VALUES ('1016', '14871', '2500', '3'); -- TRAINERS_GLOVES
INSERT INTO `bcnm_loot` VALUES ('1016', '15294', '2500', '3'); -- WARWOLF_BELT
INSERT INTO `bcnm_loot` VALUES ('1016', '645', '500', '4'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('1016', '737', '500', '4'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('1016', '644', '500', '4'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('1016', '738', '500', '4'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('1016', '702', '500', '4'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('1016', '700', '500', '4'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('1016', '703', '500', '4'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('1016', '942', '500', '4'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('1016', '823', '500', '4'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('1016', '830', '500', '4'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('1016', '1132', '500', '4'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('1016', '887', '500', '4'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('1016', '902', '500', '4'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('1016', '866', '500', '4'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('1016', '895', '500', '4'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('1016', '1465', '500', '4'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('1016', '4172', '500', '4'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('1016', '4173', '500', '4'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('1016', '4174', '500', '4'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('1016', '4175', '500', '4'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('1016', '1110', '625', '5'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('1016', '836', '625', '5'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('1016', '658', '625', '5'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('1016', '837', '625', '5'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('1016', '942', '2000', '5'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('1016', '844', '3500', '5'); -- PHOENIX_FEATHER
INSERT INTO `bcnm_loot` VALUES ('1016', '1132', '2000', '5'); -- SQUARE_OF_RAXA
-- #36 Ghelsba_Outpost: toadal_recall (lootDropId 36)
INSERT INTO `bcnm_loot` VALUES ('36', '4386', '2500', '0'); -- KING_TRUFFLE
INSERT INTO `bcnm_loot` VALUES ('36', '4373', '2500', '0'); -- WOOZYSHROOM
INSERT INTO `bcnm_loot` VALUES ('36', '4375', '2500', '0'); -- DANCESHROOM
INSERT INTO `bcnm_loot` VALUES ('36', '4374', '2500', '0'); -- SLEEPSHROOM
INSERT INTO `bcnm_loot` VALUES ('36', '0', '2500', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('36', '12389', '2500', '1'); -- MERCENARYS_TARGE
INSERT INTO `bcnm_loot` VALUES ('36', '12399', '2500', '1'); -- BEATERS_ASPIS
INSERT INTO `bcnm_loot` VALUES ('36', '12394', '2500', '1'); -- PILFERERS_ASPIS
INSERT INTO `bcnm_loot` VALUES ('36', '0', '2500', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('36', '13667', '2500', '2'); -- TRIMMERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('36', '13671', '2500', '2'); -- GENIN_MANTLE
INSERT INTO `bcnm_loot` VALUES ('36', '13663', '2500', '2'); -- WARLOCKS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('36', '0', '8000', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('36', '643', '200', '3'); -- CHUNK_OF_IRON_ORE
INSERT INTO `bcnm_loot` VALUES ('36', '736', '200', '3'); -- CHUNK_OF_SILVER_ORE
INSERT INTO `bcnm_loot` VALUES ('36', '644', '200', '3'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('36', '645', '200', '3'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('36', '651', '200', '3'); -- IRON_INGOT
INSERT INTO `bcnm_loot` VALUES ('36', '652', '200', '3'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('36', '744', '200', '3'); -- SILVER_INGOT
INSERT INTO `bcnm_loot` VALUES ('36', '653', '200', '3'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('36', '694', '200', '3'); -- CHESTNUT_LOG
INSERT INTO `bcnm_loot` VALUES ('36', '690', '200', '3'); -- ELM_LOG
INSERT INTO `bcnm_loot` VALUES ('36', '0', '5000', '4'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('36', '4386', '1250', '4'); -- KING_TRUFFLE
INSERT INTO `bcnm_loot` VALUES ('36', '4373', '1250', '4'); -- WOOZYSHROOM
INSERT INTO `bcnm_loot` VALUES ('36', '4375', '1250', '4'); -- DANCESHROOM
INSERT INTO `bcnm_loot` VALUES ('36', '4374', '1250', '4'); -- SLEEPSHROOM
INSERT INTO `bcnm_loot` VALUES ('36', '0', '1000', '5'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('36', '1601', '3000', '5'); -- MANNEQUIN_HEAD
INSERT INTO `bcnm_loot` VALUES ('36', '1602', '3000', '5'); -- MANNEQUIN_BODY
INSERT INTO `bcnm_loot` VALUES ('36', '1603', '3000', '5'); -- MANNEQUIN_HANDS
-- #65 Waughroon_Shrine: worms_turn (lootDropId 65)
INSERT INTO `bcnm_loot` VALUES ('65', '13129', '5000', '0'); -- SPIRIT_TORQUE
INSERT INTO `bcnm_loot` VALUES ('65', '748', '250', '0'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('65', '749', '250', '0'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('65', '775', '250', '0'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '770', '250', '0'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '772', '250', '0'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '774', '250', '0'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '769', '250', '0'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '773', '250', '0'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '776', '250', '0'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '771', '250', '0'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '811', '250', '0'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('65', '793', '250', '0'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('65', '790', '250', '0'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('65', '808', '250', '0'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('65', '792', '250', '0'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('65', '788', '250', '0'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('65', '815', '250', '0'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('65', '798', '250', '0'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('65', '699', '250', '0'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('65', '4174', '250', '0'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('65', '13404', '5000', '1'); -- NEMESIS_EARRING
INSERT INTO `bcnm_loot` VALUES ('65', '748', '250', '1'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('65', '749', '250', '1'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('65', '775', '250', '1'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '770', '250', '1'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '772', '250', '1'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '774', '250', '1'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '769', '250', '1'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '773', '250', '1'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '776', '250', '1'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '771', '250', '1'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '811', '250', '1'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('65', '793', '250', '1'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('65', '790', '250', '1'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('65', '808', '250', '1'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('65', '792', '250', '1'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('65', '788', '250', '1'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('65', '815', '250', '1'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('65', '798', '250', '1'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('65', '699', '250', '1'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('65', '4172', '250', '1'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('65', '13623', '5000', '2'); -- EARTH_MANTLE
INSERT INTO `bcnm_loot` VALUES ('65', '748', '250', '2'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('65', '749', '250', '2'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('65', '775', '250', '2'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '770', '250', '2'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '772', '250', '2'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '774', '250', '2'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '769', '250', '2'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '773', '250', '2'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '776', '250', '2'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '771', '250', '2'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '811', '250', '2'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('65', '793', '250', '2'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('65', '790', '250', '2'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('65', '808', '250', '2'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('65', '792', '250', '2'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('65', '788', '250', '2'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('65', '815', '250', '2'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('65', '798', '250', '2'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('65', '701', '250', '2'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('65', '699', '250', '2'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('65', '12350', '5000', '3'); -- STRIKE_SHIELD
INSERT INTO `bcnm_loot` VALUES ('65', '748', '250', '3'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('65', '749', '250', '3'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('65', '775', '250', '3'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '770', '250', '3'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '772', '250', '3'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '774', '250', '3'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '769', '250', '3'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '773', '250', '3'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '776', '250', '3'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '771', '250', '3'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('65', '811', '250', '3'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('65', '793', '250', '3'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('65', '790', '250', '3'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('65', '808', '250', '3'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('65', '792', '250', '3'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('65', '788', '250', '3'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('65', '815', '250', '3'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('65', '798', '250', '3'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('65', '701', '250', '3'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('65', '699', '250', '3'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('65', '4858', '500', '4'); -- SCROLL_OF_ICE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('65', '4717', '3000', '4'); -- SCROLL_OF_REFRESH
INSERT INTO `bcnm_loot` VALUES ('65', '4947', '1500', '4'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('65', '4896', '1500', '4'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('65', '4874', '500', '4'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('65', '4751', '1500', '4'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('65', '4714', '1500', '4'); -- SCROLL_OF_PHALANX
INSERT INTO `bcnm_loot` VALUES ('65', '4858', '500', '5'); -- SCROLL_OF_ICE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('65', '4717', '3000', '5'); -- SCROLL_OF_REFRESH
INSERT INTO `bcnm_loot` VALUES ('65', '4947', '1500', '5'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('65', '4896', '1500', '5'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('65', '4874', '500', '5'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('65', '4751', '1500', '5'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('65', '4714', '1500', '5'); -- SCROLL_OF_PHALANX
-- #74 Waughroon_Shrine: crustacean_conundrum (lootDropId 74)
INSERT INTO `bcnm_loot` VALUES ('74', '749', '2000', '0'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('74', '660', '1000', '0'); -- BRONZE_SHEET
INSERT INTO `bcnm_loot` VALUES ('74', '649', '1000', '0'); -- BRONZE_INGOT
INSERT INTO `bcnm_loot` VALUES ('74', '17519', '750', '0'); -- PLATOON_CESTI
INSERT INTO `bcnm_loot` VALUES ('74', '17993', '750', '0'); -- PLATOON_DAGGER
INSERT INTO `bcnm_loot` VALUES ('74', '16687', '750', '0'); -- PLATOON_AXE
INSERT INTO `bcnm_loot` VALUES ('74', '17202', '750', '0'); -- PLATOON_BOW
INSERT INTO `bcnm_loot` VALUES ('74', '18085', '750', '0'); -- PLATOON_LANCE
INSERT INTO `bcnm_loot` VALUES ('74', '16959', '750', '0'); -- PLATOON_SWORD
INSERT INTO `bcnm_loot` VALUES ('74', '17462', '750', '0'); -- PLATOON_MACE
INSERT INTO `bcnm_loot` VALUES ('74', '18045', '750', '0'); -- PLATOON_ZAGHNAL
INSERT INTO `bcnm_loot` VALUES ('74', '749', '2000', '1'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('74', '660', '1000', '1'); -- BRONZE_SHEET
INSERT INTO `bcnm_loot` VALUES ('74', '649', '1000', '1'); -- BRONZE_INGOT
INSERT INTO `bcnm_loot` VALUES ('74', '17519', '750', '1'); -- PLATOON_CESTI
INSERT INTO `bcnm_loot` VALUES ('74', '17993', '750', '1'); -- PLATOON_DAGGER
INSERT INTO `bcnm_loot` VALUES ('74', '16687', '750', '1'); -- PLATOON_AXE
INSERT INTO `bcnm_loot` VALUES ('74', '17202', '750', '1'); -- PLATOON_BOW
INSERT INTO `bcnm_loot` VALUES ('74', '18085', '750', '1'); -- PLATOON_LANCE
INSERT INTO `bcnm_loot` VALUES ('74', '16959', '750', '1'); -- PLATOON_SWORD
INSERT INTO `bcnm_loot` VALUES ('74', '17462', '750', '1'); -- PLATOON_MACE
INSERT INTO `bcnm_loot` VALUES ('74', '18045', '750', '1'); -- PLATOON_ZAGHNAL
INSERT INTO `bcnm_loot` VALUES ('74', '4400', '10000', '2'); -- SLICE_OF_LAND_CRAB_MEAT
INSERT INTO `bcnm_loot` VALUES ('74', '0', '5000', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('74', '881', '5000', '3'); -- CRAB_SHELL
INSERT INTO `bcnm_loot` VALUES ('74', '4221', '5000', '4'); -- BEETLE_QUIVER
INSERT INTO `bcnm_loot` VALUES ('74', '17877', '5000', '4'); -- JUG_OF_FISH_OIL_BROTH
INSERT INTO `bcnm_loot` VALUES ('74', '1602', '10000', '5'); -- MANNEQUIN_BODY
INSERT INTO `bcnm_loot` VALUES ('74', '0', '9500', '6'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('74', '1603', '500', '6'); -- MANNEQUIN_HANDS
-- #75 Waughroon_Shrine: grove_guardians (lootDropId 75)
INSERT INTO `bcnm_loot` VALUES ('75', '572', '3333', '0'); -- BAG_OF_HERB_SEEDS
INSERT INTO `bcnm_loot` VALUES ('75', '573', '3333', '0'); -- BAG_OF_VEGETABLE_SEEDS
INSERT INTO `bcnm_loot` VALUES ('75', '575', '3334', '0'); -- BAG_OF_GRAIN_SEEDS
INSERT INTO `bcnm_loot` VALUES ('75', '0', '2500', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('75', '13660', '2500', '1'); -- WRESTLERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('75', '13673', '2500', '1'); -- MAGICIANS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('75', '13664', '2500', '1'); -- PILFERERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('75', '0', '2500', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('75', '12391', '2500', '2'); -- HEALERS_SHIELD
INSERT INTO `bcnm_loot` VALUES ('75', '12401', '2500', '2'); -- GENIN_ASPIS
INSERT INTO `bcnm_loot` VALUES ('75', '12396', '2500', '2'); -- KILLER_TARGE
INSERT INTO `bcnm_loot` VALUES ('75', '0', '8000', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('75', '643', '200', '3'); -- CHUNK_OF_IRON_ORE
INSERT INTO `bcnm_loot` VALUES ('75', '736', '200', '3'); -- CHUNK_OF_SILVER_ORE
INSERT INTO `bcnm_loot` VALUES ('75', '644', '200', '3'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('75', '645', '200', '3'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('75', '651', '200', '3'); -- IRON_INGOT
INSERT INTO `bcnm_loot` VALUES ('75', '652', '200', '3'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('75', '744', '200', '3'); -- SILVER_INGOT
INSERT INTO `bcnm_loot` VALUES ('75', '653', '200', '3'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('75', '694', '200', '3'); -- CHESTNUT_LOG
INSERT INTO `bcnm_loot` VALUES ('75', '690', '200', '3'); -- ELM_LOG
INSERT INTO `bcnm_loot` VALUES ('75', '0', '5000', '4'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('75', '572', '1666', '4'); -- BAG_OF_HERB_SEEDS
INSERT INTO `bcnm_loot` VALUES ('75', '573', '1666', '4'); -- BAG_OF_VEGETABLE_SEEDS
INSERT INTO `bcnm_loot` VALUES ('75', '575', '1667', '4'); -- BAG_OF_GRAIN_SEEDS
INSERT INTO `bcnm_loot` VALUES ('75', '4222', '2500', '5'); -- HORN_QUIVER
INSERT INTO `bcnm_loot` VALUES ('75', '4223', '2500', '5'); -- SCORPION_QUIVER
INSERT INTO `bcnm_loot` VALUES ('75', '5070', '2000', '5'); -- SCROLL_OF_MAGIC_FINALE
INSERT INTO `bcnm_loot` VALUES ('75', '4868', '1000', '5'); -- SCROLL_OF_DISPEL
INSERT INTO `bcnm_loot` VALUES ('75', '4947', '1000', '5'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('75', '4751', '1000', '5'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('75', '1602', '10000', '6'); -- MANNEQUIN_BODY
INSERT INTO `bcnm_loot` VALUES ('75', '0', '9500', '7'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('75', '1603', '500', '7'); -- MANNEQUIN_HANDS
-- #77 Waughroon_Shrine: royal_jelly (lootDropId 77)
INSERT INTO `bcnm_loot` VALUES ('77', '0', '9000', '0'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('77', '13514', '1000', '0'); -- ARCHERS_RING
INSERT INTO `bcnm_loot` VALUES ('77', '14650', '4000', '1'); -- MARKSMANS_RING
INSERT INTO `bcnm_loot` VALUES ('77', '17572', '1000', '1'); -- DUSKY_STAFF
INSERT INTO `bcnm_loot` VALUES ('77', '17573', '1000', '1'); -- HIMMEL_STOCK
INSERT INTO `bcnm_loot` VALUES ('77', '17463', '1000', '1'); -- SEALED_MACE
INSERT INTO `bcnm_loot` VALUES ('77', '17203', '1000', '1'); -- SHIKAR_BOW
INSERT INTO `bcnm_loot` VALUES ('77', '14651', '4000', '2'); -- MANA_RING
INSERT INTO `bcnm_loot` VALUES ('77', '17693', '1000', '2'); -- GRUDGE_SWORD
INSERT INTO `bcnm_loot` VALUES ('77', '17936', '1000', '2'); -- DE_SAINTRES_AXE
INSERT INTO `bcnm_loot` VALUES ('77', '17696', '1000', '2'); -- BUZZARD_TUCK
INSERT INTO `bcnm_loot` VALUES ('77', '4947', '1000', '2'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('77', '4858', '2500', '3'); -- SCROLL_OF_ICE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('77', '4717', '2000', '3'); -- SCROLL_OF_REFRESH
INSERT INTO `bcnm_loot` VALUES ('77', '4947', '1500', '3'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('77', '749', '1000', '3'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('77', '748', '1000', '3'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('77', '775', '100', '3'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('77', '770', '100', '3'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('77', '772', '100', '3'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('77', '774', '100', '3'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('77', '769', '100', '3'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('77', '773', '100', '3'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('77', '776', '100', '3'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('77', '771', '100', '3'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('77', '811', '100', '3'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('77', '793', '100', '3'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('77', '790', '100', '3'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('77', '808', '100', '3'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('77', '792', '100', '3'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('77', '788', '100', '3'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('77', '815', '100', '3'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('77', '798', '100', '3'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('77', '701', '100', '3'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('77', '699', '100', '3'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('77', '4174', '100', '3'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('77', '4172', '100', '3'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('77', '4896', '2000', '4'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('77', '4874', '1000', '4'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('77', '4751', '2000', '4'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('77', '4714', '2000', '4'); -- SCROLL_OF_PHALANX
INSERT INTO `bcnm_loot` VALUES ('77', '666', '1500', '4'); -- STEEL_SHEET
INSERT INTO `bcnm_loot` VALUES ('77', '652', '1500', '4'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('77', '637', '10000', '5'); -- VIAL_OF_SLIME_OIL
INSERT INTO `bcnm_loot` VALUES ('77', '637', '10000', '6'); -- VIAL_OF_SLIME_OIL
-- #78 Waughroon_Shrine: final_bout (lootDropId 78)
INSERT INTO `bcnm_loot` VALUES ('78', '1237', '10000', '0'); -- BAG_OF_TREE_CUTTINGS
INSERT INTO `bcnm_loot` VALUES ('78', '1237', '10000', '1'); -- BAG_OF_TREE_CUTTINGS
INSERT INTO `bcnm_loot` VALUES ('78', '0', '5000', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('78', '1237', '5000', '2'); -- BAG_OF_TREE_CUTTINGS
INSERT INTO `bcnm_loot` VALUES ('78', '919', '10000', '3'); -- CLUMP_OF_BOYAHDA_MOSS
INSERT INTO `bcnm_loot` VALUES ('78', '15148', '620', '4'); -- MANA_CIRCLET
INSERT INTO `bcnm_loot` VALUES ('78', '15149', '620', '4'); -- RIVAL_RIBBON
INSERT INTO `bcnm_loot` VALUES ('78', '15150', '620', '4'); -- SHOCK_MASK
INSERT INTO `bcnm_loot` VALUES ('78', '15151', '620', '4'); -- SUPER_RIBBON
INSERT INTO `bcnm_loot` VALUES ('78', '14842', '620', '4'); -- IVORY_MITTS
INSERT INTO `bcnm_loot` VALUES ('78', '14844', '620', '4'); -- RUSH_GLOVES
INSERT INTO `bcnm_loot` VALUES ('78', '14845', '620', '4'); -- SLY_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('78', '14843', '620', '4'); -- SPIKED_FINGER_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('78', '13677', '620', '4'); -- ESOTERIC_MANTLE
INSERT INTO `bcnm_loot` VALUES ('78', '13676', '620', '4'); -- HEAVY_MANTLE
INSERT INTO `bcnm_loot` VALUES ('78', '13678', '620', '4'); -- SNIPERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('78', '13679', '620', '4'); -- TEMPLARS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('78', '13169', '620', '4'); -- BENIGN_NECKLACE
INSERT INTO `bcnm_loot` VALUES ('78', '13166', '620', '4'); -- HATEFUL_COLLAR
INSERT INTO `bcnm_loot` VALUES ('78', '13168', '620', '4'); -- INTELLECT_TORQUE
INSERT INTO `bcnm_loot` VALUES ('78', '13167', '620', '4'); -- STORM_GORGET
INSERT INTO `bcnm_loot` VALUES ('78', '15148', '620', '5'); -- MANA_CIRCLET
INSERT INTO `bcnm_loot` VALUES ('78', '15149', '620', '5'); -- RIVAL_RIBBON
INSERT INTO `bcnm_loot` VALUES ('78', '15150', '620', '5'); -- SHOCK_MASK
INSERT INTO `bcnm_loot` VALUES ('78', '15151', '620', '5'); -- SUPER_RIBBON
INSERT INTO `bcnm_loot` VALUES ('78', '14842', '620', '5'); -- IVORY_MITTS
INSERT INTO `bcnm_loot` VALUES ('78', '14844', '620', '5'); -- RUSH_GLOVES
INSERT INTO `bcnm_loot` VALUES ('78', '14845', '620', '5'); -- SLY_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('78', '14843', '620', '5'); -- SPIKED_FINGER_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('78', '13677', '620', '5'); -- ESOTERIC_MANTLE
INSERT INTO `bcnm_loot` VALUES ('78', '13676', '620', '5'); -- HEAVY_MANTLE
INSERT INTO `bcnm_loot` VALUES ('78', '13678', '620', '5'); -- SNIPERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('78', '13679', '620', '5'); -- TEMPLARS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('78', '13169', '620', '5'); -- BENIGN_NECKLACE
INSERT INTO `bcnm_loot` VALUES ('78', '13166', '620', '5'); -- HATEFUL_COLLAR
INSERT INTO `bcnm_loot` VALUES ('78', '13168', '620', '5'); -- INTELLECT_TORQUE
INSERT INTO `bcnm_loot` VALUES ('78', '13167', '620', '5'); -- STORM_GORGET
INSERT INTO `bcnm_loot` VALUES ('78', '4818', '620', '6'); -- SCROLL_OF_QUAKE
INSERT INTO `bcnm_loot` VALUES ('78', '4814', '620', '6'); -- SCROLL_OF_FREEZE
INSERT INTO `bcnm_loot` VALUES ('78', '4621', '620', '6'); -- SCROLL_OF_RAISE_II
INSERT INTO `bcnm_loot` VALUES ('78', '4719', '620', '6'); -- SCROLL_OF_REGEN_III
INSERT INTO `bcnm_loot` VALUES ('78', '1414', '620', '6'); -- PIECE_OF_WISTERIA_LUMBER
INSERT INTO `bcnm_loot` VALUES ('78', '700', '620', '6'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('78', '702', '620', '6'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('78', '703', '620', '6'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('78', '654', '620', '6'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('78', '745', '620', '6'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('78', '653', '620', '6'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('78', '866', '620', '6'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('78', '895', '620', '6'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('78', '1122', '620', '6'); -- WYVERN_SKIN
INSERT INTO `bcnm_loot` VALUES ('78', '859', '620', '6'); -- RAM_SKIN
INSERT INTO `bcnm_loot` VALUES ('78', '887', '620', '6'); -- CORAL_FRAGMENT
-- #80 Waughroon_Shrine: copycat (lootDropId 80)
INSERT INTO `bcnm_loot` VALUES ('80', '655', '10000', '0'); -- ADAMAN_INGOT
INSERT INTO `bcnm_loot` VALUES ('80', '17275', '2500', '1'); -- COFFINMAKER
INSERT INTO `bcnm_loot` VALUES ('80', '17509', '2500', '1'); -- DESTROYERS
INSERT INTO `bcnm_loot` VALUES ('80', '17207', '2500', '1'); -- EXPUNGER
INSERT INTO `bcnm_loot` VALUES ('80', '17944', '2500', '1'); -- RETRIBUTOR
INSERT INTO `bcnm_loot` VALUES ('80', '557', '3500', '2'); -- AHRIMAN_LENS
INSERT INTO `bcnm_loot` VALUES ('80', '935', '3500', '2'); -- AHRIMAN_WING
INSERT INTO `bcnm_loot` VALUES ('80', '19024', '1500', '2'); -- SWORD_STRAP
INSERT INTO `bcnm_loot` VALUES ('80', '19025', '1000', '2'); -- POLE_GRIP
INSERT INTO `bcnm_loot` VALUES ('80', '19026', '1500', '2'); -- SPEAR_STRAP
INSERT INTO `bcnm_loot` VALUES ('80', '655', '2500', '3'); -- ADAMAN_INGOT
INSERT INTO `bcnm_loot` VALUES ('80', '747', '2500', '3'); -- ORICHALCUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('80', '15327', '5000', '3'); -- FUMA_SUNE_ATE
INSERT INTO `bcnm_loot` VALUES ('80', '17700', '2500', '4'); -- DURANDAL
INSERT INTO `bcnm_loot` VALUES ('80', '18006', '2500', '4'); -- HOPLITES_HARPE
INSERT INTO `bcnm_loot` VALUES ('80', '17842', '2500', '4'); -- SORROWFUL_HARP
INSERT INTO `bcnm_loot` VALUES ('80', '14762', '2500', '4'); -- ATTILAS_EARRING
INSERT INTO `bcnm_loot` VALUES ('80', '645', '500', '5'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('80', '737', '500', '5'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('80', '644', '500', '5'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('80', '738', '500', '5'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('80', '702', '500', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('80', '700', '500', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('80', '703', '500', '5'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('80', '942', '500', '5'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('80', '823', '500', '5'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('80', '830', '500', '5'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('80', '1132', '500', '5'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('80', '887', '500', '5'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('80', '902', '500', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('80', '866', '500', '5'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('80', '895', '500', '5'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('80', '1465', '500', '5'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('80', '4172', '500', '5'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('80', '4173', '500', '5'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('80', '4174', '500', '5'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('80', '4175', '500', '5'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('80', '1110', '625', '6'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('80', '836', '625', '6'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('80', '658', '625', '6'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('80', '837', '625', '6'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('80', '942', '2000', '6'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('80', '844', '3500', '6'); -- PHOENIX_FEATHER
INSERT INTO `bcnm_loot` VALUES ('80', '1132', '2000', '6'); -- SQUARE_OF_RAXA
-- #97 Balgas_Dais: steamed_sprouts (lootDropId 97)
INSERT INTO `bcnm_loot` VALUES ('97', '13405', '5000', '0'); -- ENHANCING_EARRING
INSERT INTO `bcnm_loot` VALUES ('97', '748', '250', '0'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('97', '749', '250', '0'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('97', '775', '250', '0'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '770', '250', '0'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '772', '250', '0'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '774', '250', '0'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '769', '250', '0'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '773', '250', '0'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '776', '250', '0'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '771', '250', '0'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '811', '250', '0'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('97', '793', '250', '0'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('97', '790', '250', '0'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('97', '808', '250', '0'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('97', '792', '250', '0'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('97', '788', '250', '0'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('97', '815', '250', '0'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('97', '798', '250', '0'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('97', '699', '250', '0'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('97', '4174', '250', '0'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('97', '12349', '5000', '1'); -- BALANCE_BUCKLER
INSERT INTO `bcnm_loot` VALUES ('97', '748', '250', '1'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('97', '749', '250', '1'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('97', '775', '250', '1'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '770', '250', '1'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '772', '250', '1'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '774', '250', '1'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '769', '250', '1'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '773', '250', '1'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '776', '250', '1'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '771', '250', '1'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '811', '250', '1'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('97', '793', '250', '1'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('97', '790', '250', '1'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('97', '808', '250', '1'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('97', '792', '250', '1'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('97', '788', '250', '1'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('97', '815', '250', '1'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('97', '798', '250', '1'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('97', '699', '250', '1'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('97', '4172', '250', '1'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('97', '13237', '5000', '2'); -- SURVIVAL_BELT
INSERT INTO `bcnm_loot` VALUES ('97', '748', '250', '2'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('97', '749', '250', '2'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('97', '775', '250', '2'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '770', '250', '2'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '772', '250', '2'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '774', '250', '2'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '769', '250', '2'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '773', '250', '2'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '776', '250', '2'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '771', '250', '2'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '811', '250', '2'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('97', '793', '250', '2'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('97', '790', '250', '2'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('97', '808', '250', '2'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('97', '792', '250', '2'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('97', '788', '250', '2'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('97', '815', '250', '2'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('97', '798', '250', '2'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('97', '701', '250', '2'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('97', '699', '250', '2'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('97', '13127', '5000', '3'); -- GUARDING_GORGET
INSERT INTO `bcnm_loot` VALUES ('97', '748', '250', '3'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('97', '749', '250', '3'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('97', '775', '250', '3'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '770', '250', '3'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '772', '250', '3'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '774', '250', '3'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '769', '250', '3'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '773', '250', '3'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '776', '250', '3'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '771', '250', '3'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('97', '811', '250', '3'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('97', '793', '250', '3'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('97', '790', '250', '3'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('97', '808', '250', '3'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('97', '792', '250', '3'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('97', '788', '250', '3'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('97', '815', '250', '3'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('97', '798', '250', '3'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('97', '701', '250', '3'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('97', '699', '250', '3'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('97', '4858', '500', '4'); -- SCROLL_OF_ICE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('97', '4717', '3000', '4'); -- SCROLL_OF_REFRESH
INSERT INTO `bcnm_loot` VALUES ('97', '4947', '1500', '4'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('97', '4896', '1500', '4'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('97', '4874', '500', '4'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('97', '4751', '1500', '4'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('97', '4714', '1500', '4'); -- SCROLL_OF_PHALANX
INSERT INTO `bcnm_loot` VALUES ('97', '4858', '500', '5'); -- SCROLL_OF_ICE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('97', '4717', '3000', '5'); -- SCROLL_OF_REFRESH
INSERT INTO `bcnm_loot` VALUES ('97', '4947', '1500', '5'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('97', '4896', '1500', '5'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('97', '4874', '500', '5'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('97', '4751', '1500', '5'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('97', '4714', '1500', '5'); -- SCROLL_OF_PHALANX
-- #98 Balgas_Dais: divine_punishers (lootDropId 98)
INSERT INTO `bcnm_loot` VALUES ('98', '16726', '2500', '0'); -- FORSETIS_AXE
INSERT INTO `bcnm_loot` VALUES ('98', '17647', '2500', '0'); -- ARAMISS_RAPIER
INSERT INTO `bcnm_loot` VALUES ('98', '17491', '2500', '0'); -- SPARTAN_CESTI
INSERT INTO `bcnm_loot` VALUES ('98', '17429', '2500', '0'); -- DOMINION_MACE
INSERT INTO `bcnm_loot` VALUES ('98', '791', '400', '1'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('98', '801', '400', '1'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('98', '810', '400', '1'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('98', '784', '400', '1'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('98', '802', '400', '1'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('98', '797', '400', '1'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('98', '803', '400', '1'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('98', '805', '400', '1'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('98', '775', '400', '1'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '770', '400', '1'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '772', '400', '1'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '774', '400', '1'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '769', '400', '1'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '773', '400', '1'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '776', '400', '1'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '771', '400', '1'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '702', '400', '1'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '701', '400', '1'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '700', '400', '1'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '654', '400', '1'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '745', '400', '1'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '653', '400', '1'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '652', '400', '1'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '902', '400', '1'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('98', '887', '400', '1'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('98', '13555', '4000', '2'); -- PEACE_RING
INSERT INTO `bcnm_loot` VALUES ('98', '13624', '4000', '2'); -- ENHANCING_MANTLE
INSERT INTO `bcnm_loot` VALUES ('98', '13236', '2000', '2'); -- MASTER_BELT
INSERT INTO `bcnm_loot` VALUES ('98', '791', '400', '3'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('98', '801', '400', '3'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('98', '810', '400', '3'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('98', '784', '400', '3'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('98', '802', '400', '3'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('98', '797', '400', '3'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('98', '803', '400', '3'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('98', '805', '400', '3'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('98', '775', '400', '3'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '770', '400', '3'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '772', '400', '3'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '774', '400', '3'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '769', '400', '3'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '773', '400', '3'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '776', '400', '3'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '771', '400', '3'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '702', '400', '3'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '700', '400', '3'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '654', '400', '3'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '745', '400', '3'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '653', '400', '3'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '652', '400', '3'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '902', '400', '3'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('98', '887', '400', '3'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('98', '4173', '400', '3'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('98', '791', '400', '4'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('98', '801', '400', '4'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('98', '810', '400', '4'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('98', '784', '400', '4'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('98', '802', '400', '4'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('98', '797', '400', '4'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('98', '803', '400', '4'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('98', '805', '400', '4'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('98', '775', '400', '4'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '770', '400', '4'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '772', '400', '4'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '774', '400', '4'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '769', '400', '4'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '773', '400', '4'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '776', '400', '4'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '771', '400', '4'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '702', '400', '4'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '700', '400', '4'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '654', '400', '4'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '745', '400', '4'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '653', '400', '4'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '652', '400', '4'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '902', '400', '4'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('98', '887', '400', '4'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('98', '4175', '400', '4'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('98', '791', '400', '5'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('98', '801', '400', '5'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('98', '810', '400', '5'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('98', '784', '400', '5'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('98', '802', '400', '5'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('98', '797', '400', '5'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('98', '803', '400', '5'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('98', '805', '400', '5'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('98', '775', '400', '5'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '770', '400', '5'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '772', '400', '5'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '774', '400', '5'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '769', '400', '5'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '773', '400', '5'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '776', '400', '5'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '771', '400', '5'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('98', '701', '400', '5'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '702', '400', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '700', '400', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('98', '654', '400', '5'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '745', '400', '5'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '653', '400', '5'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '652', '400', '5'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('98', '902', '400', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('98', '887', '400', '5'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('98', '0', '8000', '6'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('98', '13054', '1000', '6'); -- FUMA_KYAHAN
INSERT INTO `bcnm_loot` VALUES ('98', '13952', '1000', '6'); -- OCHIUDOS_KOTE
-- #104 Balgas_Dais: creeping_doom (lootDropId 104)
INSERT INTO `bcnm_loot` VALUES ('104', '816', '10000', '0'); -- SPOOL_OF_SILK_THREAD
INSERT INTO `bcnm_loot` VALUES ('104', '0', '5000', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('104', '816', '5000', '1'); -- SPOOL_OF_SILK_THREAD
INSERT INTO `bcnm_loot` VALUES ('104', '0', '5000', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('104', '816', '5000', '2'); -- SPOOL_OF_SILK_THREAD
INSERT INTO `bcnm_loot` VALUES ('104', '14735', '500', '3'); -- ASHIGARU_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14734', '500', '3'); -- BEATERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14730', '500', '3'); -- ESQUIRES_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14736', '500', '3'); -- GENIN_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13437', '500', '3'); -- HEALERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14731', '500', '3'); -- KILLER_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14738', '500', '3'); -- MAGICIANS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13435', '500', '3'); -- MERCENARYS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14729', '500', '3'); -- PILFERERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14733', '500', '3'); -- SINGERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14732', '500', '3'); -- TRIMMERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13439', '500', '3'); -- WARLOCKS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13436', '500', '3'); -- WRESTLERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13438', '500', '3'); -- WIZARDS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14737', '500', '3'); -- WYVERN_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '643', '200', '3'); -- CHUNK_OF_IRON_ORE
INSERT INTO `bcnm_loot` VALUES ('104', '736', '200', '3'); -- CHUNK_OF_SILVER_ORE
INSERT INTO `bcnm_loot` VALUES ('104', '644', '200', '3'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('104', '645', '200', '3'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('104', '651', '200', '3'); -- IRON_INGOT
INSERT INTO `bcnm_loot` VALUES ('104', '652', '200', '3'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('104', '744', '200', '3'); -- SILVER_INGOT
INSERT INTO `bcnm_loot` VALUES ('104', '653', '200', '3'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('104', '694', '200', '3'); -- CHESTNUT_LOG
INSERT INTO `bcnm_loot` VALUES ('104', '690', '200', '3'); -- ELM_LOG
INSERT INTO `bcnm_loot` VALUES ('104', '807', '50', '3'); -- SARDONYX
INSERT INTO `bcnm_loot` VALUES ('104', '814', '50', '3'); -- AMBER_STONE
INSERT INTO `bcnm_loot` VALUES ('104', '795', '50', '3'); -- LAPIS_LAZULI
INSERT INTO `bcnm_loot` VALUES ('104', '806', '50', '3'); -- TOURMALINE
INSERT INTO `bcnm_loot` VALUES ('104', '809', '50', '3'); -- CLEAR_TOPAZ
INSERT INTO `bcnm_loot` VALUES ('104', '800', '50', '3'); -- AMETHYST
INSERT INTO `bcnm_loot` VALUES ('104', '796', '50', '3'); -- LIGHT_OPAL
INSERT INTO `bcnm_loot` VALUES ('104', '799', '50', '3'); -- ONYX
INSERT INTO `bcnm_loot` VALUES ('104', '4132', '100', '3'); -- HI_ETHER
INSERT INTO `bcnm_loot` VALUES ('104', '14735', '500', '4'); -- ASHIGARU_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14734', '500', '4'); -- BEATERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14730', '500', '4'); -- ESQUIRES_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14736', '500', '4'); -- GENIN_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13437', '500', '4'); -- HEALERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14731', '500', '4'); -- KILLER_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14738', '500', '4'); -- MAGICIANS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13435', '500', '4'); -- MERCENARYS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14729', '500', '4'); -- PILFERERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14733', '500', '4'); -- SINGERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14732', '500', '4'); -- TRIMMERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13439', '500', '4'); -- WARLOCKS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13436', '500', '4'); -- WRESTLERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '13438', '500', '4'); -- WIZARDS_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '14737', '500', '4'); -- WYVERN_EARRING
INSERT INTO `bcnm_loot` VALUES ('104', '643', '200', '4'); -- CHUNK_OF_IRON_ORE
INSERT INTO `bcnm_loot` VALUES ('104', '736', '200', '4'); -- CHUNK_OF_SILVER_ORE
INSERT INTO `bcnm_loot` VALUES ('104', '644', '200', '4'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('104', '645', '200', '4'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('104', '651', '200', '4'); -- IRON_INGOT
INSERT INTO `bcnm_loot` VALUES ('104', '652', '200', '4'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('104', '744', '200', '4'); -- SILVER_INGOT
INSERT INTO `bcnm_loot` VALUES ('104', '653', '200', '4'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('104', '694', '200', '4'); -- CHESTNUT_LOG
INSERT INTO `bcnm_loot` VALUES ('104', '690', '200', '4'); -- ELM_LOG
INSERT INTO `bcnm_loot` VALUES ('104', '807', '50', '4'); -- SARDONYX
INSERT INTO `bcnm_loot` VALUES ('104', '814', '50', '4'); -- AMBER_STONE
INSERT INTO `bcnm_loot` VALUES ('104', '795', '50', '4'); -- LAPIS_LAZULI
INSERT INTO `bcnm_loot` VALUES ('104', '806', '50', '4'); -- TOURMALINE
INSERT INTO `bcnm_loot` VALUES ('104', '809', '50', '4'); -- CLEAR_TOPAZ
INSERT INTO `bcnm_loot` VALUES ('104', '800', '50', '4'); -- AMETHYST
INSERT INTO `bcnm_loot` VALUES ('104', '796', '50', '4'); -- LIGHT_OPAL
INSERT INTO `bcnm_loot` VALUES ('104', '799', '50', '4'); -- ONYX
INSERT INTO `bcnm_loot` VALUES ('104', '4132', '100', '4'); -- HI_ETHER
INSERT INTO `bcnm_loot` VALUES ('104', '1134', '4500', '5'); -- SHEET_OF_BAST_PARCHMENT
INSERT INTO `bcnm_loot` VALUES ('104', '5070', '2000', '5'); -- SCROLL_OF_MAGIC_FINALE
INSERT INTO `bcnm_loot` VALUES ('104', '4751', '1000', '5'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('104', '4868', '1000', '5'); -- SCROLL_OF_DISPEL
INSERT INTO `bcnm_loot` VALUES ('104', '4947', '1000', '5'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('104', '4116', '500', '5'); -- HI_POTION
-- #108 Balgas_Dais: royal_succession (lootDropId 108)
INSERT INTO `bcnm_loot` VALUES ('108', '17821', '1000', '0'); -- KAGEHIDE
INSERT INTO `bcnm_loot` VALUES ('108', '17787', '1000', '0'); -- OHAGURO
INSERT INTO `bcnm_loot` VALUES ('108', '17994', '1000', '0'); -- CALVELEYS_DAGGER
INSERT INTO `bcnm_loot` VALUES ('108', '17463', '1000', '0'); -- SEALED_MACE
INSERT INTO `bcnm_loot` VALUES ('108', '13164', '4000', '0'); -- AGILE_GORGET
INSERT INTO `bcnm_loot` VALUES ('108', '775', '100', '0'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '770', '100', '0'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '772', '100', '0'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '774', '100', '0'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '769', '100', '0'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '773', '100', '0'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '776', '100', '0'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '771', '100', '0'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '811', '100', '0'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('108', '793', '100', '0'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('108', '790', '100', '0'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('108', '808', '100', '0'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('108', '792', '100', '0'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('108', '788', '100', '0'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('108', '815', '100', '0'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('108', '798', '100', '0'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('108', '749', '100', '0'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('108', '701', '100', '0'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('108', '699', '100', '0'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('108', '4174', '100', '0'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('108', '17573', '1000', '1'); -- HIMMEL_STOCK
INSERT INTO `bcnm_loot` VALUES ('108', '17572', '1000', '1'); -- DUSKY_STAFF
INSERT INTO `bcnm_loot` VALUES ('108', '17995', '1000', '1'); -- JONGLEURS_DAGGER
INSERT INTO `bcnm_loot` VALUES ('108', '17203', '1000', '1'); -- SHIKAR_BOW
INSERT INTO `bcnm_loot` VALUES ('108', '13165', '4000', '1'); -- JAGD_GORGET
INSERT INTO `bcnm_loot` VALUES ('108', '775', '100', '1'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '770', '100', '1'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '772', '100', '1'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '774', '100', '1'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '769', '100', '1'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '773', '100', '1'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '776', '100', '1'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '771', '100', '1'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('108', '811', '100', '1'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('108', '793', '100', '1'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('108', '790', '100', '1'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('108', '808', '100', '1'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('108', '792', '100', '1'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('108', '788', '100', '1'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('108', '815', '100', '1'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('108', '798', '100', '1'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('108', '749', '100', '1'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('108', '701', '100', '1'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('108', '699', '100', '1'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('108', '4172', '100', '1'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('108', '4858', '3000', '2'); -- SCROLL_OF_ICE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('108', '4717', '2000', '2'); -- SCROLL_OF_REFRESH
INSERT INTO `bcnm_loot` VALUES ('108', '4947', '2000', '2'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('108', '748', '3000', '2'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('108', '4896', '2000', '3'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('108', '4874', '1000', '3'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('108', '4751', '2000', '3'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('108', '4714', '2000', '3'); -- SCROLL_OF_PHALANX
INSERT INTO `bcnm_loot` VALUES ('108', '829', '3000', '3'); -- SQUARE_OF_SILK_CLOTH
INSERT INTO `bcnm_loot` VALUES ('108', '4468', '10000', '4'); -- BUNCH_OF_PAMAMAS
INSERT INTO `bcnm_loot` VALUES ('108', '4596', '10000', '5'); -- BUNCH_OF_WILD_PAMAMAS
-- #109 Balgas_Dais: rapid_raptors (lootDropId 109)
INSERT INTO `bcnm_loot` VALUES ('109', '853', '10000', '0'); -- RAPTOR_SKIN
INSERT INTO `bcnm_loot` VALUES ('109', '853', '10000', '1'); -- RAPTOR_SKIN
INSERT INTO `bcnm_loot` VALUES ('109', '853', '10000', '2'); -- RAPTOR_SKIN
INSERT INTO `bcnm_loot` VALUES ('109', '15148', '620', '3'); -- MANA_CIRCLET
INSERT INTO `bcnm_loot` VALUES ('109', '15149', '620', '3'); -- RIVAL_RIBBON
INSERT INTO `bcnm_loot` VALUES ('109', '15150', '620', '3'); -- SHOCK_MASK
INSERT INTO `bcnm_loot` VALUES ('109', '15151', '620', '3'); -- SUPER_RIBBON
INSERT INTO `bcnm_loot` VALUES ('109', '14842', '620', '3'); -- IVORY_MITTS
INSERT INTO `bcnm_loot` VALUES ('109', '14844', '620', '3'); -- RUSH_GLOVES
INSERT INTO `bcnm_loot` VALUES ('109', '14845', '620', '3'); -- SLY_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('109', '14843', '620', '3'); -- SPIKED_FINGER_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('109', '13677', '620', '3'); -- ESOTERIC_MANTLE
INSERT INTO `bcnm_loot` VALUES ('109', '13676', '620', '3'); -- HEAVY_MANTLE
INSERT INTO `bcnm_loot` VALUES ('109', '13678', '620', '3'); -- SNIPERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('109', '13679', '620', '3'); -- TEMPLARS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('109', '13169', '620', '3'); -- BENIGN_NECKLACE
INSERT INTO `bcnm_loot` VALUES ('109', '13166', '620', '3'); -- HATEFUL_COLLAR
INSERT INTO `bcnm_loot` VALUES ('109', '13168', '620', '3'); -- INTELLECT_TORQUE
INSERT INTO `bcnm_loot` VALUES ('109', '13167', '620', '3'); -- STORM_GORGET
INSERT INTO `bcnm_loot` VALUES ('109', '15148', '620', '4'); -- MANA_CIRCLET
INSERT INTO `bcnm_loot` VALUES ('109', '15149', '620', '4'); -- RIVAL_RIBBON
INSERT INTO `bcnm_loot` VALUES ('109', '15150', '620', '4'); -- SHOCK_MASK
INSERT INTO `bcnm_loot` VALUES ('109', '15151', '620', '4'); -- SUPER_RIBBON
INSERT INTO `bcnm_loot` VALUES ('109', '14842', '620', '4'); -- IVORY_MITTS
INSERT INTO `bcnm_loot` VALUES ('109', '14844', '620', '4'); -- RUSH_GLOVES
INSERT INTO `bcnm_loot` VALUES ('109', '14845', '620', '4'); -- SLY_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('109', '14843', '620', '4'); -- SPIKED_FINGER_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('109', '13677', '620', '4'); -- ESOTERIC_MANTLE
INSERT INTO `bcnm_loot` VALUES ('109', '13676', '620', '4'); -- HEAVY_MANTLE
INSERT INTO `bcnm_loot` VALUES ('109', '13678', '620', '4'); -- SNIPERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('109', '13679', '620', '4'); -- TEMPLARS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('109', '13169', '620', '4'); -- BENIGN_NECKLACE
INSERT INTO `bcnm_loot` VALUES ('109', '13166', '620', '4'); -- HATEFUL_COLLAR
INSERT INTO `bcnm_loot` VALUES ('109', '13168', '620', '4'); -- INTELLECT_TORQUE
INSERT INTO `bcnm_loot` VALUES ('109', '13167', '620', '4'); -- STORM_GORGET
INSERT INTO `bcnm_loot` VALUES ('109', '700', '400', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('109', '702', '400', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('109', '703', '400', '5'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('109', '644', '400', '5'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('109', '737', '400', '5'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('109', '645', '400', '5'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('109', '738', '400', '5'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('109', '653', '400', '5'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('109', '745', '400', '5'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('109', '654', '400', '5'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('109', '746', '400', '5'); -- PLATINUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('109', '895', '400', '5'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('109', '887', '400', '5'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('109', '902', '400', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('109', '866', '400', '5'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('109', '859', '400', '5'); -- RAM_SKIN
INSERT INTO `bcnm_loot` VALUES ('109', '1116', '400', '5'); -- MANTICORE_HIDE
INSERT INTO `bcnm_loot` VALUES ('109', '1122', '400', '5'); -- WYVERN_SKIN
INSERT INTO `bcnm_loot` VALUES ('109', '4814', '400', '5'); -- SCROLL_OF_FREEZE
INSERT INTO `bcnm_loot` VALUES ('109', '4818', '400', '5'); -- SCROLL_OF_QUAKE
INSERT INTO `bcnm_loot` VALUES ('109', '4621', '400', '5'); -- SCROLL_OF_RAISE_II
INSERT INTO `bcnm_loot` VALUES ('109', '4719', '400', '5'); -- SCROLL_OF_REGEN_III
INSERT INTO `bcnm_loot` VALUES ('109', '4896', '400', '5'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('109', '4902', '400', '5'); -- LIGHT_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('109', '4172', '200', '5'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('109', '4174', '200', '5'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('109', '700', '400', '6'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('109', '702', '400', '6'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('109', '703', '400', '6'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('109', '644', '400', '6'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('109', '737', '400', '6'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('109', '645', '400', '6'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('109', '738', '400', '6'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('109', '653', '400', '6'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('109', '745', '400', '6'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('109', '654', '400', '6'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('109', '746', '400', '6'); -- PLATINUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('109', '895', '400', '6'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('109', '887', '400', '6'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('109', '902', '400', '6'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('109', '866', '400', '6'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('109', '859', '400', '6'); -- RAM_SKIN
INSERT INTO `bcnm_loot` VALUES ('109', '1116', '400', '6'); -- MANTICORE_HIDE
INSERT INTO `bcnm_loot` VALUES ('109', '1122', '400', '6'); -- WYVERN_SKIN
INSERT INTO `bcnm_loot` VALUES ('109', '4814', '400', '6'); -- SCROLL_OF_FREEZE
INSERT INTO `bcnm_loot` VALUES ('109', '4818', '400', '6'); -- SCROLL_OF_QUAKE
INSERT INTO `bcnm_loot` VALUES ('109', '4621', '400', '6'); -- SCROLL_OF_RAISE_II
INSERT INTO `bcnm_loot` VALUES ('109', '4719', '400', '6'); -- SCROLL_OF_REGEN_III
INSERT INTO `bcnm_loot` VALUES ('109', '4896', '400', '6'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('109', '4902', '400', '6'); -- LIGHT_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('109', '4172', '200', '6'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('109', '4174', '200', '6'); -- VILE_ELIXIR
-- #110 Balgas_Dais: wild_wild_whiskers (lootDropId 1110)
INSERT INTO `bcnm_loot` VALUES ('1110', '1591', '10000', '0'); -- HIGH_QUALITY_COEURL_HIDE
INSERT INTO `bcnm_loot` VALUES ('1110', '1591', '10000', '1'); -- HIGH_QUALITY_COEURL_HIDE
INSERT INTO `bcnm_loot` VALUES ('1110', '1591', '10000', '2'); -- HIGH_QUALITY_COEURL_HIDE
INSERT INTO `bcnm_loot` VALUES ('1110', '646', '10000', '3'); -- CHUNK_OF_ADAMAN_ORE
INSERT INTO `bcnm_loot` VALUES ('1110', '5253', '10000', '4'); -- HERMES_QUENCHER
INSERT INTO `bcnm_loot` VALUES ('1110', '4213', '10000', '5'); -- ICARUS_WING
INSERT INTO `bcnm_loot` VALUES ('1110', '15293', '3500', '6'); -- GLEEMANS_BELT
INSERT INTO `bcnm_loot` VALUES ('1110', '15292', '6500', '6'); -- PENITENTS_ROPE
INSERT INTO `bcnm_loot` VALUES ('1110', '14663', '5000', '7'); -- TELEPORT_RING_MEA
INSERT INTO `bcnm_loot` VALUES ('1110', '14665', '5000', '7'); -- TELEPORT_RING_YHOAT
INSERT INTO `bcnm_loot` VALUES ('1110', '0', '9500', '8'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('1110', '15185', '500', '8'); -- WALKURE_MASK
INSERT INTO `bcnm_loot` VALUES ('1110', '769', '400', '9'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('1110', '771', '400', '9'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('1110', '770', '400', '9'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1110', '772', '400', '9'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('1110', '773', '400', '9'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('1110', '774', '400', '9'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1110', '776', '400', '9'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('1110', '775', '400', '9'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('1110', '791', '400', '9'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('1110', '801', '400', '9'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('1110', '810', '400', '9'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('1110', '784', '400', '9'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('1110', '802', '400', '9'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('1110', '797', '400', '9'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('1110', '803', '400', '9'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('1110', '805', '400', '9'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('1110', '700', '400', '9'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('1110', '702', '400', '9'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('1110', '652', '400', '9'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('1110', '653', '400', '9'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('1110', '745', '400', '9'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('1110', '654', '400', '9'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('1110', '4173', '600', '9'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('1110', '4175', '600', '9'); -- VILE_ELIXIR_P1
-- #111 Balgas_Dais: seasons_greetings (lootDropId 1111)
INSERT INTO `bcnm_loot` VALUES ('1111', '1446', '3500', '0'); -- LACQUER_TREE_LOG
INSERT INTO `bcnm_loot` VALUES ('1111', '722', '3500', '0'); -- DIVINE_LOG
INSERT INTO `bcnm_loot` VALUES ('1111', '19024', '1500', '0'); -- SWORD_STRAP
INSERT INTO `bcnm_loot` VALUES ('1111', '19025', '1000', '0'); -- POLE_GRIP
INSERT INTO `bcnm_loot` VALUES ('1111', '19026', '1500', '0'); -- SPEAR_STRAP
INSERT INTO `bcnm_loot` VALUES ('1111', '18378', '2000', '1'); -- SUBDUER
INSERT INTO `bcnm_loot` VALUES ('1111', '17451', '2000', '1'); -- MORGENSTERN
INSERT INTO `bcnm_loot` VALUES ('1111', '18217', '2000', '1'); -- RAMPAGER
INSERT INTO `bcnm_loot` VALUES ('1111', '17589', '2000', '1'); -- THYRSUSSTAB
INSERT INTO `bcnm_loot` VALUES ('1111', '17207', '2000', '1'); -- EXPUNGER
INSERT INTO `bcnm_loot` VALUES ('1111', '655', '2500', '2'); -- ADAMAN_INGOT
INSERT INTO `bcnm_loot` VALUES ('1111', '747', '2500', '2'); -- ORICHALCUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('1111', '15328', '5000', '2'); -- ROOT_SABOTS
INSERT INTO `bcnm_loot` VALUES ('1111', '17700', '2500', '3'); -- DURANDAL
INSERT INTO `bcnm_loot` VALUES ('1111', '18006', '2500', '3'); -- HOPLITES_HARPE
INSERT INTO `bcnm_loot` VALUES ('1111', '17842', '2500', '3'); -- SORROWFUL_HARP
INSERT INTO `bcnm_loot` VALUES ('1111', '14762', '2500', '3'); -- ATTILAS_EARRING
INSERT INTO `bcnm_loot` VALUES ('1111', '645', '500', '4'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('1111', '737', '500', '4'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('1111', '644', '500', '4'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('1111', '738', '500', '4'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('1111', '702', '500', '4'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('1111', '700', '500', '4'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('1111', '703', '500', '4'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('1111', '942', '500', '4'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('1111', '823', '500', '4'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('1111', '830', '500', '4'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('1111', '1132', '500', '4'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('1111', '887', '500', '4'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('1111', '902', '500', '4'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('1111', '866', '500', '4'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('1111', '895', '500', '4'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('1111', '1465', '500', '4'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('1111', '4172', '500', '4'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('1111', '4173', '500', '4'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('1111', '4174', '500', '4'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('1111', '4175', '500', '4'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('1111', '1110', '625', '5'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('1111', '836', '625', '5'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('1111', '658', '625', '5'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('1111', '837', '625', '5'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('1111', '942', '2000', '5'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('1111', '844', '3500', '5'); -- PHOENIX_FEATHER
INSERT INTO `bcnm_loot` VALUES ('1111', '1132', '2000', '5'); -- SQUARE_OF_RAXA
-- #112 Balgas_Dais: royale_ramble (lootDropId 1112)
INSERT INTO `bcnm_loot` VALUES ('1112', '972', '2500', '0'); -- KING_OF_CUPS_CARD
INSERT INTO `bcnm_loot` VALUES ('1112', '985', '2500', '0'); -- KING_OF_BATONS_CARD
INSERT INTO `bcnm_loot` VALUES ('1112', '998', '2500', '0'); -- KING_OF_SWORDS_CARD
INSERT INTO `bcnm_loot` VALUES ('1112', '1011', '2500', '0'); -- KING_OF_COINS_CARD
INSERT INTO `bcnm_loot` VALUES ('1112', '747', '10000', '1'); -- ORICHALCUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('1112', '17275', '2500', '2'); -- COFFINMAKER
INSERT INTO `bcnm_loot` VALUES ('1112', '17509', '2500', '2'); -- DESTROYERS
INSERT INTO `bcnm_loot` VALUES ('1112', '17699', '2500', '2'); -- DISSECTOR
INSERT INTO `bcnm_loot` VALUES ('1112', '18097', '2500', '2'); -- GONDO_SHIZUNORI
INSERT INTO `bcnm_loot` VALUES ('1112', '15186', '6000', '3'); -- TRUMP_CROWN
INSERT INTO `bcnm_loot` VALUES ('1112', '19027', '1000', '3'); -- CLAYMORE_GRIP
INSERT INTO `bcnm_loot` VALUES ('1112', '19025', '1000', '3'); -- POLE_GRIP
INSERT INTO `bcnm_loot` VALUES ('1112', '19024', '2000', '3'); -- SWORD_STRAP
INSERT INTO `bcnm_loot` VALUES ('1112', '15295', '2500', '4'); -- HIERARCH_BELT
INSERT INTO `bcnm_loot` VALUES ('1112', '12407', '2500', '4'); -- PALMERINS_SHIELD
INSERT INTO `bcnm_loot` VALUES ('1112', '14871', '2500', '4'); -- TRAINERS_GLOVES
INSERT INTO `bcnm_loot` VALUES ('1112', '15294', '2500', '4'); -- WARWOLF_BELT
INSERT INTO `bcnm_loot` VALUES ('1112', '645', '500', '5'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('1112', '737', '500', '5'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('1112', '644', '500', '5'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('1112', '738', '500', '5'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('1112', '702', '500', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('1112', '700', '500', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('1112', '703', '500', '5'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('1112', '942', '500', '5'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('1112', '823', '500', '5'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('1112', '830', '500', '5'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('1112', '1132', '500', '5'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('1112', '887', '500', '5'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('1112', '902', '500', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('1112', '866', '500', '5'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('1112', '895', '500', '5'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('1112', '1465', '500', '5'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('1112', '4172', '500', '5'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('1112', '4173', '500', '5'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('1112', '4174', '500', '5'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('1112', '4175', '500', '5'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('1112', '1110', '625', '6'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('1112', '836', '625', '6'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('1112', '658', '625', '6'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('1112', '837', '625', '6'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('1112', '942', '2000', '6'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('1112', '844', '3500', '6'); -- PHOENIX_FEATHER
INSERT INTO `bcnm_loot` VALUES ('1112', '1132', '2000', '6'); -- SQUARE_OF_RAXA
-- #113 Balgas_Dais: moa_constrictors (lootDropId 1113)
INSERT INTO `bcnm_loot` VALUES ('1113', '854', '10000', '0'); -- COCKATRICE_SKIN
INSERT INTO `bcnm_loot` VALUES ('1113', '854', '10000', '1'); -- COCKATRICE_SKIN
INSERT INTO `bcnm_loot` VALUES ('1113', '17207', '2500', '2'); -- EXPUNGER
INSERT INTO `bcnm_loot` VALUES ('1113', '18005', '2500', '2'); -- HEART_SNATCHER
INSERT INTO `bcnm_loot` VALUES ('1113', '17451', '2500', '2'); -- MORGENSTERN
INSERT INTO `bcnm_loot` VALUES ('1113', '18053', '2500', '2'); -- GRAVEDIGGER
INSERT INTO `bcnm_loot` VALUES ('1113', '0', '3000', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('1113', '1014', '3000', '3'); -- DODO_SKIN
INSERT INTO `bcnm_loot` VALUES ('1113', '19027', '1000', '3'); -- CLAYMORE_GRIP
INSERT INTO `bcnm_loot` VALUES ('1113', '19025', '1000', '3'); -- POLE_GRIP
INSERT INTO `bcnm_loot` VALUES ('1113', '19026', '2000', '3'); -- SPEAR_STRAP
INSERT INTO `bcnm_loot` VALUES ('1113', '655', '2500', '4'); -- ADAMAN_INGOT
INSERT INTO `bcnm_loot` VALUES ('1113', '747', '2500', '4'); -- ORICHALCUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('1113', '12408', '5000', '4'); -- ABSORBING_SHIELD
INSERT INTO `bcnm_loot` VALUES ('1113', '15325', '2500', '5'); -- EVOKERS_BOOTS
INSERT INTO `bcnm_loot` VALUES ('1113', '14872', '2500', '5'); -- OSTREGER_MITTS
INSERT INTO `bcnm_loot` VALUES ('1113', '15181', '2500', '5'); -- PINEAL_HAT
INSERT INTO `bcnm_loot` VALUES ('1113', '15387', '2500', '5'); -- TRACKERS_KECKS
INSERT INTO `bcnm_loot` VALUES ('1113', '645', '500', '6'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('1113', '737', '500', '6'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('1113', '644', '500', '6'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('1113', '738', '500', '6'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('1113', '702', '500', '6'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('1113', '700', '500', '6'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('1113', '703', '500', '6'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('1113', '942', '500', '6'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('1113', '823', '500', '6'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('1113', '830', '500', '6'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('1113', '1132', '500', '6'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('1113', '887', '500', '6'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('1113', '902', '500', '6'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('1113', '866', '500', '6'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('1113', '895', '500', '6'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('1113', '1465', '500', '6'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('1113', '4172', '500', '6'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('1113', '4173', '500', '6'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('1113', '4174', '500', '6'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('1113', '4175', '500', '6'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('1113', '1110', '625', '7'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('1113', '836', '625', '7'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('1113', '658', '625', '7'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('1113', '837', '625', '7'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('1113', '942', '2000', '7'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('1113', '844', '3500', '7'); -- PHOENIX_FEATHER
INSERT INTO `bcnm_loot` VALUES ('1113', '1132', '2000', '7'); -- SQUARE_OF_RAXA
-- #162 Throne_Room: kindred_spirits (lootDropId 162)
INSERT INTO `bcnm_loot` VALUES ('162', '17574', '500', '0'); -- ARCHALAUSS_POLE
INSERT INTO `bcnm_loot` VALUES ('162', '17647', '500', '0'); -- ARAMISS_RAPIER
INSERT INTO `bcnm_loot` VALUES ('162', '17615', '500', '0'); -- CHICKEN_KNIFE
INSERT INTO `bcnm_loot` VALUES ('162', '17429', '500', '0'); -- DOMINION_MACE
INSERT INTO `bcnm_loot` VALUES ('162', '17648', '500', '0'); -- DRAGVANDIL
INSERT INTO `bcnm_loot` VALUES ('162', '17430', '500', '0'); -- FEY_WAND
INSERT INTO `bcnm_loot` VALUES ('162', '16726', '500', '0'); -- FORSETIS_AXE
INSERT INTO `bcnm_loot` VALUES ('162', '17379', '500', '0'); -- HAMELIN_FLUTE
INSERT INTO `bcnm_loot` VALUES ('162', '16684', '500', '0'); -- KABRAKANS_AXE
INSERT INTO `bcnm_loot` VALUES ('162', '17190', '500', '0'); -- SARNGA
INSERT INTO `bcnm_loot` VALUES ('162', '17491', '500', '0'); -- SPARTAN_CESTI
INSERT INTO `bcnm_loot` VALUES ('162', '16788', '500', '0'); -- VASSAGOS_SCYTHE
INSERT INTO `bcnm_loot` VALUES ('162', '17235', '800', '0'); -- ARMBRUST
INSERT INTO `bcnm_loot` VALUES ('162', '18172', '800', '0'); -- LIGHT_BOOMERANG
INSERT INTO `bcnm_loot` VALUES ('162', '17822', '800', '0'); -- OMOKAGE
INSERT INTO `bcnm_loot` VALUES ('162', '17788', '800', '0'); -- SAIREN
INSERT INTO `bcnm_loot` VALUES ('162', '18087', '800', '0'); -- SCHWARZ_LANCE
INSERT INTO `bcnm_loot` VALUES ('162', '17574', '500', '1'); -- ARCHALAUSS_POLE
INSERT INTO `bcnm_loot` VALUES ('162', '17647', '500', '1'); -- ARAMISS_RAPIER
INSERT INTO `bcnm_loot` VALUES ('162', '17615', '500', '1'); -- CHICKEN_KNIFE
INSERT INTO `bcnm_loot` VALUES ('162', '17429', '500', '1'); -- DOMINION_MACE
INSERT INTO `bcnm_loot` VALUES ('162', '17648', '500', '1'); -- DRAGVANDIL
INSERT INTO `bcnm_loot` VALUES ('162', '17430', '500', '1'); -- FEY_WAND
INSERT INTO `bcnm_loot` VALUES ('162', '16726', '500', '1'); -- FORSETIS_AXE
INSERT INTO `bcnm_loot` VALUES ('162', '17379', '500', '1'); -- HAMELIN_FLUTE
INSERT INTO `bcnm_loot` VALUES ('162', '16684', '500', '1'); -- KABRAKANS_AXE
INSERT INTO `bcnm_loot` VALUES ('162', '17190', '500', '1'); -- SARNGA
INSERT INTO `bcnm_loot` VALUES ('162', '17491', '500', '1'); -- SPARTAN_CESTI
INSERT INTO `bcnm_loot` VALUES ('162', '16788', '500', '1'); -- VASSAGOS_SCYTHE
INSERT INTO `bcnm_loot` VALUES ('162', '17235', '800', '1'); -- ARMBRUST
INSERT INTO `bcnm_loot` VALUES ('162', '18172', '800', '1'); -- LIGHT_BOOMERANG
INSERT INTO `bcnm_loot` VALUES ('162', '17822', '800', '1'); -- OMOKAGE
INSERT INTO `bcnm_loot` VALUES ('162', '17788', '800', '1'); -- SAIREN
INSERT INTO `bcnm_loot` VALUES ('162', '18087', '800', '1'); -- SCHWARZ_LANCE
INSERT INTO `bcnm_loot` VALUES ('162', '17574', '500', '2'); -- ARCHALAUSS_POLE
INSERT INTO `bcnm_loot` VALUES ('162', '17647', '500', '2'); -- ARAMISS_RAPIER
INSERT INTO `bcnm_loot` VALUES ('162', '17615', '500', '2'); -- CHICKEN_KNIFE
INSERT INTO `bcnm_loot` VALUES ('162', '17429', '500', '2'); -- DOMINION_MACE
INSERT INTO `bcnm_loot` VALUES ('162', '17648', '500', '2'); -- DRAGVANDIL
INSERT INTO `bcnm_loot` VALUES ('162', '17430', '500', '2'); -- FEY_WAND
INSERT INTO `bcnm_loot` VALUES ('162', '16726', '500', '2'); -- FORSETIS_AXE
INSERT INTO `bcnm_loot` VALUES ('162', '17379', '500', '2'); -- HAMELIN_FLUTE
INSERT INTO `bcnm_loot` VALUES ('162', '16684', '500', '2'); -- KABRAKANS_AXE
INSERT INTO `bcnm_loot` VALUES ('162', '17190', '500', '2'); -- SARNGA
INSERT INTO `bcnm_loot` VALUES ('162', '17491', '500', '2'); -- SPARTAN_CESTI
INSERT INTO `bcnm_loot` VALUES ('162', '16788', '500', '2'); -- VASSAGOS_SCYTHE
INSERT INTO `bcnm_loot` VALUES ('162', '17235', '800', '2'); -- ARMBRUST
INSERT INTO `bcnm_loot` VALUES ('162', '18172', '800', '2'); -- LIGHT_BOOMERANG
INSERT INTO `bcnm_loot` VALUES ('162', '17822', '800', '2'); -- OMOKAGE
INSERT INTO `bcnm_loot` VALUES ('162', '17788', '800', '2'); -- SAIREN
INSERT INTO `bcnm_loot` VALUES ('162', '18087', '800', '2'); -- SCHWARZ_LANCE
INSERT INTO `bcnm_loot` VALUES ('162', '791', '400', '3'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('162', '801', '400', '3'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('162', '810', '400', '3'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('162', '784', '400', '3'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('162', '802', '400', '3'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('162', '797', '400', '3'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('162', '803', '400', '3'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('162', '805', '400', '3'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('162', '775', '400', '3'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('162', '770', '400', '3'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('162', '772', '400', '3'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('162', '774', '400', '3'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('162', '769', '400', '3'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('162', '773', '400', '3'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('162', '776', '400', '3'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('162', '771', '400', '3'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('162', '702', '400', '3'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('162', '700', '400', '3'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('162', '654', '400', '3'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('162', '745', '400', '3'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('162', '653', '400', '3'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('162', '652', '400', '3'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('162', '902', '400', '3'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('162', '887', '400', '3'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('162', '4173', '200', '3'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('162', '4175', '200', '3'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('162', '4749', '2500', '4'); -- SCROLL_OF_RERAISE_II
INSERT INTO `bcnm_loot` VALUES ('162', '4754', '2500', '4'); -- SCROLL_OF_FIRE_III
INSERT INTO `bcnm_loot` VALUES ('162', '5030', '2500', '4'); -- SCROLL_OF_CARNAGE_ELEGY
INSERT INTO `bcnm_loot` VALUES ('162', '4897', '2500', '4'); -- ICE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('162', '886', '10000', '5'); -- DEMON_SKULL
-- #193 Chamber_of_Oracles: legion_xi_comitatensis (lootDropId 193)
INSERT INTO `bcnm_loot` VALUES ('193', '13148', '2500', '0'); -- EVASION_TORQUE
INSERT INTO `bcnm_loot` VALUES ('193', '13159', '2500', '0'); -- NINJUTSU_TORQUE
INSERT INTO `bcnm_loot` VALUES ('193', '13149', '2500', '0'); -- PARRYING_TORQUE
INSERT INTO `bcnm_loot` VALUES ('193', '13158', '2500', '0'); -- SUMMONING_TORQUE
INSERT INTO `bcnm_loot` VALUES ('193', '751', '5000', '1'); -- PLATINUM_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('193', '4896', '1000', '1'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('193', '4874', '1000', '1'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('193', '4751', '1000', '1'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('193', '4714', '1000', '1'); -- SCROLL_OF_PHALANX
INSERT INTO `bcnm_loot` VALUES ('193', '4621', '1000', '1'); -- SCROLL_OF_RAISE_II
INSERT INTO `bcnm_loot` VALUES ('193', '751', '5000', '2'); -- PLATINUM_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('193', '737', '500', '2'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '645', '500', '2'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '1262', '500', '2'); -- CHUNK_OF_DARK_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '1258', '500', '2'); -- CHUNK_OF_EARTH_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '1255', '500', '2'); -- CHUNK_OF_FIRE_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '1256', '500', '2'); -- CHUNK_OF_ICE_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '1259', '500', '2'); -- CHUNK_OF_LIGHTNING_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '1261', '500', '2'); -- CHUNK_OF_LIGHT_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '1260', '500', '2'); -- CHUNK_OF_WATER_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '1257', '500', '2'); -- CHUNK_OF_WIND_ORE
INSERT INTO `bcnm_loot` VALUES ('193', '13152', '2500', '3'); -- DIVINE_TORQUE
INSERT INTO `bcnm_loot` VALUES ('193', '13156', '2500', '3'); -- ELEMENTAL_TORQUE
INSERT INTO `bcnm_loot` VALUES ('193', '13154', '2500', '3'); -- ENHANCING_TORQUE
INSERT INTO `bcnm_loot` VALUES ('193', '13151', '2500', '3'); -- GUARDING_TORQUE
INSERT INTO `bcnm_loot` VALUES ('193', '791', '400', '4'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('193', '801', '400', '4'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('193', '810', '400', '4'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('193', '784', '400', '4'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('193', '802', '400', '4'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('193', '797', '400', '4'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('193', '803', '400', '4'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('193', '805', '400', '4'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('193', '775', '400', '4'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '770', '400', '4'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '772', '400', '4'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '774', '400', '4'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '769', '400', '4'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '773', '400', '4'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '776', '400', '4'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '771', '400', '4'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '702', '400', '4'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('193', '700', '400', '4'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('193', '654', '400', '4'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('193', '745', '400', '4'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('193', '653', '400', '4'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('193', '652', '400', '4'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('193', '902', '400', '4'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('193', '887', '400', '4'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('193', '4173', '200', '4'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('193', '4175', '200', '4'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('193', '791', '400', '5'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('193', '801', '400', '5'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('193', '810', '400', '5'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('193', '784', '400', '5'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('193', '802', '400', '5'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('193', '797', '400', '5'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('193', '803', '400', '5'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('193', '805', '400', '5'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('193', '775', '400', '5'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '770', '400', '5'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '772', '400', '5'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '774', '400', '5'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '769', '400', '5'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '773', '400', '5'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '776', '400', '5'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '771', '400', '5'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('193', '702', '400', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('193', '700', '400', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('193', '654', '400', '5'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('193', '745', '400', '5'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('193', '653', '400', '5'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('193', '652', '400', '5'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('193', '902', '400', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('193', '887', '400', '5'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('193', '4173', '200', '5'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('193', '4175', '200', '5'); -- VILE_ELIXIR_P1
-- #197 Chamber_of_Oracles: cactuar_suave (lootDropId 197)
INSERT INTO `bcnm_loot` VALUES ('197', '916', '10000', '0'); -- CACTUAR_NEEDLE
INSERT INTO `bcnm_loot` VALUES ('197', '1236', '10000', '1'); -- BAG_OF_CACTUS_STEMS
INSERT INTO `bcnm_loot` VALUES ('197', '17999', '1875', '2'); -- TAILLEFERS_DAGGER
INSERT INTO `bcnm_loot` VALUES ('197', '18089', '1875', '2'); -- SCHILTRON_SPEAR
INSERT INTO `bcnm_loot` VALUES ('197', '17246', '1875', '2'); -- ZISKAS_CROSSBOW
INSERT INTO `bcnm_loot` VALUES ('197', '17790', '1875', '2'); -- UNJI
INSERT INTO `bcnm_loot` VALUES ('197', '658', '625', '2'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('197', '837', '625', '2'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('197', '836', '625', '2'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('197', '1110', '625', '2'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('197', '15152', '2500', '3'); -- CACTUAR_RIBBON
INSERT INTO `bcnm_loot` VALUES ('197', '19025', '2000', '3'); -- POLE_GRIP
INSERT INTO `bcnm_loot` VALUES ('197', '19024', '1500', '3'); -- SWORD_STRAP
INSERT INTO `bcnm_loot` VALUES ('197', '19026', '1500', '3'); -- SPEAR_STRAP
INSERT INTO `bcnm_loot` VALUES ('197', '4174', '1250', '3'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('197', '4175', '1250', '3'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('197', '0', '1500', '4'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('197', '18048', '1500', '4'); -- KING_MAKER
INSERT INTO `bcnm_loot` VALUES ('197', '18372', '1500', '4'); -- BALANS_SWORD
INSERT INTO `bcnm_loot` VALUES ('197', '17997', '1500', '4'); -- ARGENT_DAGGER
INSERT INTO `bcnm_loot` VALUES ('197', '17577', '1500', '4'); -- CAPRICORN_STAFF
INSERT INTO `bcnm_loot` VALUES ('197', '4902', '500', '4'); -- LIGHT_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('197', '4613', '500', '4'); -- SCROLL_OF_CURE_V
INSERT INTO `bcnm_loot` VALUES ('197', '4748', '500', '4'); -- SCROLL_OF_RAISE_III
INSERT INTO `bcnm_loot` VALUES ('197', '4659', '500', '4'); -- SCROLL_OF_SHELL_IV
INSERT INTO `bcnm_loot` VALUES ('197', '4774', '500', '4'); -- SCROLL_OF_THUNDER_III
INSERT INTO `bcnm_loot` VALUES ('197', '645', '550', '5'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('197', '737', '560', '5'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('197', '644', '560', '5'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('197', '738', '550', '5'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('197', '702', '560', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('197', '700', '560', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('197', '703', '550', '5'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('197', '942', '550', '5'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('197', '823', '560', '5'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('197', '830', '560', '5'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('197', '1132', '550', '5'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('197', '887', '550', '5'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('197', '902', '550', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('197', '866', '550', '5'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('197', '895', '560', '5'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('197', '1465', '560', '5'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('197', '4172', '560', '5'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('197', '4173', '560', '5'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('197', '0', '3600', '6'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('197', '645', '400', '6'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('197', '737', '400', '6'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('197', '644', '400', '6'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('197', '738', '400', '6'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('197', '702', '400', '6'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('197', '700', '400', '6'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('197', '703', '400', '6'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('197', '942', '400', '6'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('197', '823', '400', '6'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('197', '830', '400', '6'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('197', '1132', '400', '6'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('197', '887', '400', '6'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('197', '902', '400', '6'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('197', '866', '400', '6'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('197', '895', '400', '6'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('197', '1465', '400', '6'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('197', '0', '3000', '7'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('197', '1110', '435', '7'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('197', '836', '435', '7'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('197', '658', '435', '7'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('197', '837', '435', '7'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('197', '942', '1400', '7'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('197', '844', '2450', '7'); -- PHOENIX_FEATHER
INSERT INTO `bcnm_loot` VALUES ('197', '1132', '1400', '7'); -- SQUARE_OF_RAXA
-- #198 Chamber_of_Oracles: eye_of_the_storm (lootDropId 198)
INSERT INTO `bcnm_loot` VALUES ('198', '1124', '10000', '0'); -- WYVERN_WING
INSERT INTO `bcnm_loot` VALUES ('198', '1122', '10000', '1'); -- WYVERN_SKIN
INSERT INTO `bcnm_loot` VALUES ('198', '18373', '1875', '2'); -- BALINS_SWORD
INSERT INTO `bcnm_loot` VALUES ('198', '17998', '1875', '2'); -- THANATOS_BASELARD
INSERT INTO `bcnm_loot` VALUES ('198', '17938', '1875', '2'); -- WOODVILLES_AXE
INSERT INTO `bcnm_loot` VALUES ('198', '17579', '1875', '2'); -- WYVERN_PERCH
INSERT INTO `bcnm_loot` VALUES ('198', '658', '625', '2'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('198', '837', '625', '2'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('198', '836', '625', '2'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('198', '1110', '625', '2'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('198', '18092', '2500', '3'); -- BOURDONASSE
INSERT INTO `bcnm_loot` VALUES ('198', '19025', '2000', '3'); -- POLE_GRIP
INSERT INTO `bcnm_loot` VALUES ('198', '19024', '1500', '3'); -- SWORD_STRAP
INSERT INTO `bcnm_loot` VALUES ('198', '19027', '1500', '3'); -- CLAYMORE_GRIP
INSERT INTO `bcnm_loot` VALUES ('198', '4175', '1250', '3'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('198', '4174', '1250', '3'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('198', '0', '1500', '4'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('198', '18089', '1500', '4'); -- SCHILTRON_SPEAR
INSERT INTO `bcnm_loot` VALUES ('198', '17999', '1500', '4'); -- TAILLEFERS_DAGGER
INSERT INTO `bcnm_loot` VALUES ('198', '17790', '1500', '4'); -- UNJI
INSERT INTO `bcnm_loot` VALUES ('198', '17246', '1500', '4'); -- ZISKAS_CROSSBOW
INSERT INTO `bcnm_loot` VALUES ('198', '4902', '500', '4'); -- LIGHT_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('198', '4613', '500', '4'); -- SCROLL_OF_CURE_V
INSERT INTO `bcnm_loot` VALUES ('198', '4748', '500', '4'); -- SCROLL_OF_RAISE_III
INSERT INTO `bcnm_loot` VALUES ('198', '4659', '500', '4'); -- SCROLL_OF_SHELL_IV
INSERT INTO `bcnm_loot` VALUES ('198', '4774', '500', '4'); -- SCROLL_OF_THUNDER_III
INSERT INTO `bcnm_loot` VALUES ('198', '645', '550', '5'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('198', '737', '560', '5'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('198', '644', '560', '5'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('198', '738', '550', '5'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('198', '702', '560', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('198', '700', '560', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('198', '703', '550', '5'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('198', '942', '550', '5'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('198', '823', '560', '5'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('198', '830', '560', '5'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('198', '1132', '550', '5'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('198', '887', '550', '5'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('198', '902', '550', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('198', '866', '550', '5'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('198', '895', '560', '5'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('198', '1465', '560', '5'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('198', '4172', '560', '5'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('198', '4173', '560', '5'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('198', '0', '3600', '6'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('198', '645', '400', '6'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('198', '737', '400', '6'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('198', '644', '400', '6'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('198', '738', '400', '6'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('198', '702', '400', '6'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('198', '700', '400', '6'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('198', '703', '400', '6'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('198', '942', '400', '6'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('198', '823', '400', '6'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('198', '830', '400', '6'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('198', '1132', '400', '6'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('198', '887', '400', '6'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('198', '902', '400', '6'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('198', '866', '400', '6'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('198', '895', '400', '6'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('198', '1465', '400', '6'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('198', '0', '3000', '7'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('198', '1110', '425', '7'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('198', '836', '425', '7'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('198', '658', '425', '7'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('198', '837', '425', '7'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('198', '942', '1400', '7'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('198', '844', '2450', '7'); -- PHOENIX_FEATHER
INSERT INTO `bcnm_loot` VALUES ('198', '1132', '1400', '7'); -- SQUARE_OF_RAXA
-- #515 QuBia_Arena: infernal_swarm (lootDropId 515)
INSERT INTO `bcnm_loot` VALUES ('515', '0', '1000', '0'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('515', '13425', '600', '0'); -- GUARDIAN_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13420', '600', '0'); -- KAMPFER_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13433', '600', '0'); -- CONJURERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13431', '600', '0'); -- SHINOBI_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13429', '600', '0'); -- TRACKERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13422', '600', '0'); -- SORCERERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13419', '600', '0'); -- SOLDIERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13427', '600', '0'); -- TAMERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13421', '600', '0'); -- MEDICINE_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13432', '600', '0'); -- DRAKE_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13423', '600', '0'); -- FENCERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13428', '600', '0'); -- MINSTRELS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13424', '600', '0'); -- ROGUES_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13430', '600', '0'); -- RONIN_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13426', '600', '0'); -- SLAYERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '0', '3000', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('515', '1110', '435', '1'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('515', '836', '435', '1'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('515', '658', '435', '1'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('515', '837', '435', '1'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('515', '942', '1400', '1'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('515', '844', '2450', '1'); -- PHOENIX_FEATHER
INSERT INTO `bcnm_loot` VALUES ('515', '1132', '1400', '1'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('515', '13261', '1600', '2'); -- OCEAN_SASH
INSERT INTO `bcnm_loot` VALUES ('515', '13264', '1600', '2'); -- JUNGLE_SASH
INSERT INTO `bcnm_loot` VALUES ('515', '13263', '1600', '2'); -- STEPPE_SASH
INSERT INTO `bcnm_loot` VALUES ('515', '13265', '1600', '2'); -- DESERT_SASH
INSERT INTO `bcnm_loot` VALUES ('515', '13262', '1600', '2'); -- FOREST_SASH
INSERT INTO `bcnm_loot` VALUES ('515', '4613', '400', '2'); -- SCROLL_OF_CURE_V
INSERT INTO `bcnm_loot` VALUES ('515', '4659', '400', '2'); -- SCROLL_OF_SHELL_IV
INSERT INTO `bcnm_loot` VALUES ('515', '4902', '400', '2'); -- LIGHT_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('515', '4748', '400', '2'); -- SCROLL_OF_RAISE_III
INSERT INTO `bcnm_loot` VALUES ('515', '4774', '400', '2'); -- SCROLL_OF_THUNDER_III
INSERT INTO `bcnm_loot` VALUES ('515', '0', '7000', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('515', '13425', '200', '3'); -- GUARDIAN_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13420', '200', '3'); -- KAMPFER_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13433', '200', '3'); -- CONJURERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13431', '200', '3'); -- SHINOBI_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13429', '200', '3'); -- TRACKERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13422', '200', '3'); -- SORCERERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13419', '200', '3'); -- SOLDIERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13427', '200', '3'); -- TAMERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13421', '200', '3'); -- MEDICINE_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13432', '200', '3'); -- DRAKE_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13423', '200', '3'); -- FENCERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13428', '200', '3'); -- MINSTRELS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13424', '200', '3'); -- ROGUES_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13430', '200', '3'); -- RONIN_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '13426', '200', '3'); -- SLAYERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('515', '0', '2500', '4'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('515', '4174', '1250', '4'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('515', '4175', '1250', '4'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('515', '19027', '1500', '4'); -- CLAYMORE_GRIP
INSERT INTO `bcnm_loot` VALUES ('515', '19025', '2000', '4'); -- POLE_GRIP
INSERT INTO `bcnm_loot` VALUES ('515', '19026', '1500', '4'); -- SPEAR_STRAP
INSERT INTO `bcnm_loot` VALUES ('515', '0', '3600', '5'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('515', '645', '400', '5'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('515', '737', '400', '5'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('515', '644', '400', '5'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('515', '738', '400', '5'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('515', '702', '400', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('515', '700', '400', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('515', '703', '400', '5'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('515', '942', '400', '5'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('515', '823', '400', '5'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('515', '830', '400', '5'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('515', '1132', '400', '5'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('515', '887', '400', '5'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('515', '902', '400', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('515', '866', '400', '5'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('515', '895', '400', '5'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('515', '1465', '400', '5'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('515', '645', '550', '6'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('515', '737', '560', '6'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('515', '644', '560', '6'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('515', '738', '550', '6'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('515', '702', '560', '6'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('515', '700', '560', '6'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('515', '703', '550', '6'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('515', '942', '550', '6'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('515', '823', '560', '6'); -- SPOOL_OF_GOLD_THREAD
INSERT INTO `bcnm_loot` VALUES ('515', '830', '560', '6'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('515', '1132', '550', '6'); -- SQUARE_OF_RAXA
INSERT INTO `bcnm_loot` VALUES ('515', '887', '550', '6'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('515', '902', '550', '6'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('515', '866', '550', '6'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('515', '895', '560', '6'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('515', '1465', '560', '6'); -- SLAB_OF_GRANITE
INSERT INTO `bcnm_loot` VALUES ('515', '4172', '560', '6'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('515', '4173', '560', '6'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('515', '1110', '625', '7'); -- VIAL_OF_BLACK_BEETLE_BLOOD
INSERT INTO `bcnm_loot` VALUES ('515', '836', '625', '7'); -- SQUARE_OF_DAMASCENE_CLOTH
INSERT INTO `bcnm_loot` VALUES ('515', '658', '625', '7'); -- DAMASCUS_INGOT
INSERT INTO `bcnm_loot` VALUES ('515', '837', '625', '7'); -- SPOOL_OF_MALBORO_FIBER
INSERT INTO `bcnm_loot` VALUES ('515', '942', '2000', '7'); -- PHILOSOPHERS_STONE
INSERT INTO `bcnm_loot` VALUES ('515', '844', '3500', '7'); -- PHOENIX_FEATHER
INSERT INTO `bcnm_loot` VALUES ('515', '1132', '2000', '7'); -- SQUARE_OF_RAXA
-- #520 QuBia_Arena: demolition_squad (lootDropId 520)
INSERT INTO `bcnm_loot` VALUES ('520', '14833', '1250', '0'); -- MARINE_M_GLOVES
INSERT INTO `bcnm_loot` VALUES ('520', '14834', '1250', '0'); -- MARINE_F_GLOVES
INSERT INTO `bcnm_loot` VALUES ('520', '14835', '1250', '0'); -- WOOD_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('520', '14836', '1250', '0'); -- WOOD_GLOVES
INSERT INTO `bcnm_loot` VALUES ('520', '14837', '1250', '0'); -- CREEK_M_MITTS
INSERT INTO `bcnm_loot` VALUES ('520', '14838', '1250', '0'); -- CREEK_F_MITTS
INSERT INTO `bcnm_loot` VALUES ('520', '14839', '1250', '0'); -- RIVER_GAUNTLETS
INSERT INTO `bcnm_loot` VALUES ('520', '14840', '1250', '0'); -- DUNE_BRACERS
INSERT INTO `bcnm_loot` VALUES ('520', '481', '200', '1'); -- BLACK_CHIP
INSERT INTO `bcnm_loot` VALUES ('520', '475', '200', '1'); -- BLUE_CHIP
INSERT INTO `bcnm_loot` VALUES ('520', '478', '200', '1'); -- CLEAR_CHIP
INSERT INTO `bcnm_loot` VALUES ('520', '477', '200', '1'); -- GREEN_CHIP
INSERT INTO `bcnm_loot` VALUES ('520', '479', '200', '1'); -- PURPLE_CHIP
INSERT INTO `bcnm_loot` VALUES ('520', '474', '200', '1'); -- RED_CHIP
INSERT INTO `bcnm_loot` VALUES ('520', '480', '200', '1'); -- WHITE_CHIP
INSERT INTO `bcnm_loot` VALUES ('520', '476', '200', '1'); -- YELLOW_CHIP
INSERT INTO `bcnm_loot` VALUES ('520', '791', '350', '1'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('520', '801', '350', '1'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('520', '810', '350', '1'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('520', '784', '350', '1'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('520', '802', '350', '1'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('520', '797', '350', '1'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('520', '803', '350', '1'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('520', '805', '350', '1'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('520', '775', '350', '1'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '770', '350', '1'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '772', '350', '1'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '774', '350', '1'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '769', '350', '1'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '773', '350', '1'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '776', '350', '1'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '771', '350', '1'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '702', '350', '1'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('520', '700', '350', '1'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('520', '887', '350', '1'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('520', '654', '350', '1'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('520', '902', '350', '1'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('520', '745', '350', '1'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('520', '653', '350', '1'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('520', '652', '350', '1'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('520', '791', '400', '2'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('520', '801', '400', '2'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('520', '810', '400', '2'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('520', '784', '400', '2'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('520', '802', '400', '2'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('520', '797', '400', '2'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('520', '803', '400', '2'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('520', '805', '400', '2'); -- ZIRCON
INSERT INTO `bcnm_loot` VALUES ('520', '775', '400', '2'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '770', '400', '2'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '772', '400', '2'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '774', '400', '2'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '769', '400', '2'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '773', '400', '2'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '776', '400', '2'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '771', '400', '2'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('520', '702', '400', '2'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('520', '700', '400', '2'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('520', '654', '400', '2'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('520', '745', '400', '2'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('520', '653', '400', '2'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('520', '652', '400', '2'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('520', '902', '400', '2'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('520', '887', '400', '2'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('520', '4173', '200', '2'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('520', '4175', '200', '2'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('520', '4812', '3333', '3'); -- SCROLL_OF_FLARE
INSERT INTO `bcnm_loot` VALUES ('520', '5005', '3333', '3'); -- SCROLL_OF_VALOR_MINUET_IV
INSERT INTO `bcnm_loot` VALUES ('520', '4749', '3334', '3'); -- SCROLL_OF_RERAISE_II
-- #521 QuBia_Arena: die_by_the_sword (lootDropId 521)
INSERT INTO `bcnm_loot` VALUES ('521', '16655', '10000', '0'); -- RUSTY_PICK
INSERT INTO `bcnm_loot` VALUES ('521', '0', '5000', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('521', '16655', '2500', '1'); -- RUSTY_PICK
INSERT INTO `bcnm_loot` VALUES ('521', '16606', '1000', '1'); -- RUSTY_GREATSWORD
INSERT INTO `bcnm_loot` VALUES ('521', '887', '500', '1'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('521', '745', '500', '1'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '746', '500', '1'); -- PLATINUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '15285', '250', '2'); -- AVATAR_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15271', '250', '2'); -- AXE_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15272', '250', '2'); -- CESTUS_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15276', '250', '2'); -- DAGGER_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15281', '250', '2'); -- GUN_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15282', '250', '2'); -- KATANA_OBI
INSERT INTO `bcnm_loot` VALUES ('521', '15284', '250', '2'); -- LANCE_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15273', '250', '2'); -- MACE_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15279', '250', '2'); -- PICK_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15275', '250', '2'); -- RAPIER_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15283', '250', '2'); -- SARASHI
INSERT INTO `bcnm_loot` VALUES ('521', '15278', '250', '2'); -- SCYTHE_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15277', '250', '2'); -- SHIELD_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15280', '250', '2'); -- SONG_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15274', '250', '2'); -- STAFF_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '14735', '250', '2'); -- ASHIGARU_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14734', '250', '2'); -- BEATERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14730', '250', '2'); -- ESQUIRES_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14736', '250', '2'); -- GENIN_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14731', '250', '2'); -- KILLER_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14738', '250', '2'); -- MAGICIANS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '13435', '250', '2'); -- MERCENARYS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14729', '250', '2'); -- PILFERERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14733', '250', '2'); -- SINGERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14732', '250', '2'); -- TRIMMERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '13439', '250', '2'); -- WARLOCKS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '13438', '250', '2'); -- WIZARDS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '13436', '250', '2'); -- WRESTLERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14737', '250', '2'); -- WYVERN_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '643', '200', '2'); -- CHUNK_OF_IRON_ORE
INSERT INTO `bcnm_loot` VALUES ('521', '736', '200', '2'); -- CHUNK_OF_SILVER_ORE
INSERT INTO `bcnm_loot` VALUES ('521', '644', '200', '2'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('521', '645', '200', '2'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('521', '651', '200', '2'); -- IRON_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '652', '200', '2'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '744', '200', '2'); -- SILVER_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '653', '200', '2'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '694', '200', '2'); -- CHESTNUT_LOG
INSERT INTO `bcnm_loot` VALUES ('521', '690', '200', '2'); -- ELM_LOG
INSERT INTO `bcnm_loot` VALUES ('521', '807', '50', '2'); -- SARDONYX
INSERT INTO `bcnm_loot` VALUES ('521', '814', '50', '2'); -- AMBER_STONE
INSERT INTO `bcnm_loot` VALUES ('521', '795', '50', '2'); -- LAPIS_LAZULI
INSERT INTO `bcnm_loot` VALUES ('521', '806', '50', '2'); -- TOURMALINE
INSERT INTO `bcnm_loot` VALUES ('521', '809', '50', '2'); -- CLEAR_TOPAZ
INSERT INTO `bcnm_loot` VALUES ('521', '800', '50', '2'); -- AMETHYST
INSERT INTO `bcnm_loot` VALUES ('521', '796', '50', '2'); -- LIGHT_OPAL
INSERT INTO `bcnm_loot` VALUES ('521', '799', '50', '2'); -- ONYX
INSERT INTO `bcnm_loot` VALUES ('521', '4132', '100', '2'); -- HI_ETHER
INSERT INTO `bcnm_loot` VALUES ('521', '15285', '250', '3'); -- AVATAR_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15271', '250', '3'); -- AXE_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15272', '250', '3'); -- CESTUS_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15276', '250', '3'); -- DAGGER_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15281', '250', '3'); -- GUN_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15282', '250', '3'); -- KATANA_OBI
INSERT INTO `bcnm_loot` VALUES ('521', '15284', '250', '3'); -- LANCE_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15273', '250', '3'); -- MACE_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15279', '250', '3'); -- PICK_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15275', '250', '3'); -- RAPIER_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15283', '250', '3'); -- SARASHI
INSERT INTO `bcnm_loot` VALUES ('521', '15278', '250', '3'); -- SCYTHE_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15277', '250', '3'); -- SHIELD_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15280', '250', '3'); -- SONG_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '15274', '250', '3'); -- STAFF_BELT
INSERT INTO `bcnm_loot` VALUES ('521', '14735', '250', '3'); -- ASHIGARU_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14734', '250', '3'); -- BEATERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14730', '250', '3'); -- ESQUIRES_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14736', '250', '3'); -- GENIN_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14731', '250', '3'); -- KILLER_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14738', '250', '3'); -- MAGICIANS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '13435', '250', '3'); -- MERCENARYS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14729', '250', '3'); -- PILFERERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14733', '250', '3'); -- SINGERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14732', '250', '3'); -- TRIMMERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '13439', '250', '3'); -- WARLOCKS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '13438', '250', '3'); -- WIZARDS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '13436', '250', '3'); -- WRESTLERS_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '14737', '250', '3'); -- WYVERN_EARRING
INSERT INTO `bcnm_loot` VALUES ('521', '643', '200', '3'); -- CHUNK_OF_IRON_ORE
INSERT INTO `bcnm_loot` VALUES ('521', '736', '200', '3'); -- CHUNK_OF_SILVER_ORE
INSERT INTO `bcnm_loot` VALUES ('521', '644', '200', '3'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('521', '645', '200', '3'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('521', '651', '200', '3'); -- IRON_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '652', '200', '3'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '744', '200', '3'); -- SILVER_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '653', '200', '3'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('521', '694', '200', '3'); -- CHESTNUT_LOG
INSERT INTO `bcnm_loot` VALUES ('521', '690', '200', '3'); -- ELM_LOG
INSERT INTO `bcnm_loot` VALUES ('521', '807', '50', '3'); -- SARDONYX
INSERT INTO `bcnm_loot` VALUES ('521', '814', '50', '3'); -- AMBER_STONE
INSERT INTO `bcnm_loot` VALUES ('521', '795', '50', '3'); -- LAPIS_LAZULI
INSERT INTO `bcnm_loot` VALUES ('521', '806', '50', '3'); -- TOURMALINE
INSERT INTO `bcnm_loot` VALUES ('521', '809', '50', '3'); -- CLEAR_TOPAZ
INSERT INTO `bcnm_loot` VALUES ('521', '800', '50', '3'); -- AMETHYST
INSERT INTO `bcnm_loot` VALUES ('521', '796', '50', '3'); -- LIGHT_OPAL
INSERT INTO `bcnm_loot` VALUES ('521', '799', '50', '3'); -- ONYX
INSERT INTO `bcnm_loot` VALUES ('521', '4132', '100', '3'); -- HI_ETHER
INSERT INTO `bcnm_loot` VALUES ('521', '0', '4500', '4'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('521', '5070', '1500', '4'); -- SCROLL_OF_MAGIC_FINALE
INSERT INTO `bcnm_loot` VALUES ('521', '4716', '1400', '4'); -- SCROLL_OF_REGEN
INSERT INTO `bcnm_loot` VALUES ('521', '4751', '700', '4'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('521', '4868', '700', '4'); -- SCROLL_OF_DISPEL
INSERT INTO `bcnm_loot` VALUES ('521', '4947', '700', '4'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('521', '4116', '500', '4'); -- HI_POTION
INSERT INTO `bcnm_loot` VALUES ('521', '0', '9000', '5'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('521', '1603', '1000', '5'); -- MANNEQUIN_HANDS
INSERT INTO `bcnm_loot` VALUES ('521', '0', '9000', '6'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('521', '1602', '1000', '6'); -- MANNEQUIN_BODY
INSERT INTO `bcnm_loot` VALUES ('521', '0', '9000', '7'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('521', '1601', '1000', '7'); -- MANNEQUIN_HEAD
-- #525 QuBia_Arena: factory_rejects (lootDropId 525)
INSERT INTO `bcnm_loot` VALUES ('525', '17995', '1000', '0'); -- JONGLEURS_DAGGER
INSERT INTO `bcnm_loot` VALUES ('525', '17572', '1000', '0'); -- DUSKY_STAFF
INSERT INTO `bcnm_loot` VALUES ('525', '18210', '1000', '0'); -- RAIFU
INSERT INTO `bcnm_loot` VALUES ('525', '17696', '1000', '0'); -- BUZZARD_TUCK
INSERT INTO `bcnm_loot` VALUES ('525', '13674', '4000', '0'); -- AGILE_MANTLE
INSERT INTO `bcnm_loot` VALUES ('525', '775', '100', '0'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '770', '100', '0'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '772', '100', '0'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '774', '100', '0'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '769', '100', '0'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '773', '100', '0'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '776', '100', '0'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '771', '100', '0'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '811', '100', '0'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('525', '793', '100', '0'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('525', '790', '100', '0'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('525', '808', '100', '0'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('525', '792', '100', '0'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('525', '788', '100', '0'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('525', '815', '100', '0'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('525', '798', '100', '0'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('525', '749', '100', '0'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('525', '701', '100', '0'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('525', '699', '100', '0'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('525', '4174', '100', '0'); -- VILE_ELIXIR
INSERT INTO `bcnm_loot` VALUES ('525', '18086', '1000', '1'); -- BEHOURD_LANCE
INSERT INTO `bcnm_loot` VALUES ('525', '17787', '1000', '1'); -- OHAGURO
INSERT INTO `bcnm_loot` VALUES ('525', '17821', '1000', '1'); -- KAGEHIDE
INSERT INTO `bcnm_loot` VALUES ('525', '4751', '1000', '1'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('525', '13675', '4000', '1'); -- REARGUARD_MANTLE
INSERT INTO `bcnm_loot` VALUES ('525', '775', '100', '1'); -- BLACK_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '770', '100', '1'); -- BLUE_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '772', '100', '1'); -- GREEN_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '774', '100', '1'); -- PURPLE_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '769', '100', '1'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '773', '100', '1'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '776', '100', '1'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '771', '100', '1'); -- YELLOW_ROCK
INSERT INTO `bcnm_loot` VALUES ('525', '811', '100', '1'); -- AMETRINE
INSERT INTO `bcnm_loot` VALUES ('525', '793', '100', '1'); -- BLACK_PEARL
INSERT INTO `bcnm_loot` VALUES ('525', '790', '100', '1'); -- GARNET
INSERT INTO `bcnm_loot` VALUES ('525', '808', '100', '1'); -- GOSHENITE
INSERT INTO `bcnm_loot` VALUES ('525', '792', '100', '1'); -- PEARL
INSERT INTO `bcnm_loot` VALUES ('525', '788', '100', '1'); -- PERIDOT
INSERT INTO `bcnm_loot` VALUES ('525', '815', '100', '1'); -- SPHENE
INSERT INTO `bcnm_loot` VALUES ('525', '798', '100', '1'); -- TURQUOISE
INSERT INTO `bcnm_loot` VALUES ('525', '749', '100', '1'); -- MYTHRIL_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('525', '701', '100', '1'); -- ROSEWOOD_LOG
INSERT INTO `bcnm_loot` VALUES ('525', '699', '100', '1'); -- OAK_LOG
INSERT INTO `bcnm_loot` VALUES ('525', '4172', '100', '1'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('525', '4858', '3000', '2'); -- SCROLL_OF_ICE_SPIKES
INSERT INTO `bcnm_loot` VALUES ('525', '4717', '2000', '2'); -- SCROLL_OF_REFRESH
INSERT INTO `bcnm_loot` VALUES ('525', '4947', '2000', '2'); -- SCROLL_OF_UTSUSEMI_NI
INSERT INTO `bcnm_loot` VALUES ('525', '748', '3000', '2'); -- GOLD_BEASTCOIN
INSERT INTO `bcnm_loot` VALUES ('525', '4896', '2000', '3'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('525', '4874', '1000', '3'); -- SCROLL_OF_ABSORB_STR
INSERT INTO `bcnm_loot` VALUES ('525', '4751', '2000', '3'); -- SCROLL_OF_ERASE
INSERT INTO `bcnm_loot` VALUES ('525', '4714', '2000', '3'); -- SCROLL_OF_PHALANX
INSERT INTO `bcnm_loot` VALUES ('525', '703', '3000', '3'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('525', '1165', '10000', '4'); -- DOLL_SHARD
INSERT INTO `bcnm_loot` VALUES ('525', '914', '10000', '5'); -- VIAL_OF_MERCURY
-- #526 QuBia_Arena: idol_thoughts (lootDropId 526)
INSERT INTO `bcnm_loot` VALUES ('526', '955', '10000', '0'); -- GOLEM_SHARD
INSERT INTO `bcnm_loot` VALUES ('526', '644', '10000', '1'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('526', '644', '10000', '2'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('526', '1441', '5000', '3'); -- LIBATION_ABJURATION
INSERT INTO `bcnm_loot` VALUES ('526', '1442', '5000', '3'); -- OBLATION_ABJURATION
INSERT INTO `bcnm_loot` VALUES ('526', '18175', '2500', '4'); -- OPTICAL_NEEDLE
INSERT INTO `bcnm_loot` VALUES ('526', '18177', '2500', '4'); -- KAKANPU
INSERT INTO `bcnm_loot` VALUES ('526', '18174', '2500', '4'); -- MANTRA_COIN
INSERT INTO `bcnm_loot` VALUES ('526', '18176', '2500', '4'); -- NAZAR_BONJUK
INSERT INTO `bcnm_loot` VALUES ('526', '700', '400', '5'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('526', '702', '400', '5'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('526', '703', '400', '5'); -- PETRIFIED_LOG
INSERT INTO `bcnm_loot` VALUES ('526', '644', '400', '5'); -- CHUNK_OF_MYTHRIL_ORE
INSERT INTO `bcnm_loot` VALUES ('526', '737', '400', '5'); -- CHUNK_OF_GOLD_ORE
INSERT INTO `bcnm_loot` VALUES ('526', '645', '400', '5'); -- CHUNK_OF_DARKSTEEL_ORE
INSERT INTO `bcnm_loot` VALUES ('526', '738', '400', '5'); -- CHUNK_OF_PLATINUM_ORE
INSERT INTO `bcnm_loot` VALUES ('526', '653', '400', '5'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('526', '745', '400', '5'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('526', '654', '400', '5'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('526', '746', '400', '5'); -- PLATINUM_INGOT
INSERT INTO `bcnm_loot` VALUES ('526', '895', '400', '5'); -- RAM_HORN
INSERT INTO `bcnm_loot` VALUES ('526', '887', '400', '5'); -- CORAL_FRAGMENT
INSERT INTO `bcnm_loot` VALUES ('526', '902', '400', '5'); -- DEMON_HORN
INSERT INTO `bcnm_loot` VALUES ('526', '866', '400', '5'); -- HANDFUL_OF_WYVERN_SCALES
INSERT INTO `bcnm_loot` VALUES ('526', '859', '400', '5'); -- RAM_SKIN
INSERT INTO `bcnm_loot` VALUES ('526', '1116', '400', '5'); -- MANTICORE_HIDE
INSERT INTO `bcnm_loot` VALUES ('526', '1122', '400', '5'); -- WYVERN_SKIN
INSERT INTO `bcnm_loot` VALUES ('526', '4814', '400', '5'); -- SCROLL_OF_FREEZE
INSERT INTO `bcnm_loot` VALUES ('526', '4818', '400', '5'); -- SCROLL_OF_QUAKE
INSERT INTO `bcnm_loot` VALUES ('526', '4621', '400', '5'); -- SCROLL_OF_RAISE_II
INSERT INTO `bcnm_loot` VALUES ('526', '4719', '400', '5'); -- SCROLL_OF_REGEN_III
INSERT INTO `bcnm_loot` VALUES ('526', '4896', '400', '5'); -- FIRE_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('526', '4902', '400', '5'); -- LIGHT_SPIRIT_PACT
INSERT INTO `bcnm_loot` VALUES ('526', '4172', '200', '5'); -- RERAISER
INSERT INTO `bcnm_loot` VALUES ('526', '4174', '200', '5'); -- VILE_ELIXIR
-- #528 QuBia_Arena: celery (lootDropId 528)
INSERT INTO `bcnm_loot` VALUES ('528', '1441', '10000', '0'); -- LIBATION_ABJURATION
INSERT INTO `bcnm_loot` VALUES ('528', '1442', '10000', '1'); -- OBLATION_ABJURATION
INSERT INTO `bcnm_loot` VALUES ('528', '830', '10000', '2'); -- SQUARE_OF_RAINBOW_CLOTH
INSERT INTO `bcnm_loot` VALUES ('528', '829', '10000', '3'); -- SQUARE_OF_SILK_CLOTH
INSERT INTO `bcnm_loot` VALUES ('528', '829', '10000', '4'); -- SQUARE_OF_SILK_CLOTH
INSERT INTO `bcnm_loot` VALUES ('528', '829', '10000', '5'); -- SQUARE_OF_SILK_CLOTH
INSERT INTO `bcnm_loot` VALUES ('528', '14662', '2500', '6'); -- TELEPORT_RING_DEM
INSERT INTO `bcnm_loot` VALUES ('528', '14663', '2500', '6'); -- TELEPORT_RING_MEA
INSERT INTO `bcnm_loot` VALUES ('528', '17841', '2500', '6'); -- NURSEMAIDS_HARP
INSERT INTO `bcnm_loot` VALUES ('528', '18004', '2500', '6'); -- TRAILERS_KUKRI
INSERT INTO `bcnm_loot` VALUES ('528', '14761', '2500', '7'); -- ELUSIVE_EARRING
INSERT INTO `bcnm_loot` VALUES ('528', '13691', '2500', '7'); -- KNIGHTLY_MANTLE
INSERT INTO `bcnm_loot` VALUES ('528', '13689', '2500', '7'); -- HI_ETHER_TANK
INSERT INTO `bcnm_loot` VALUES ('528', '13688', '2500', '7'); -- HI_POTION_TANK
INSERT INTO `bcnm_loot` VALUES ('528', '0', '9500', '8'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('528', '15185', '500', '8'); -- WALKURE_MASK
INSERT INTO `bcnm_loot` VALUES ('528', '791', '500', '9'); -- AQUAMARINE
INSERT INTO `bcnm_loot` VALUES ('528', '801', '500', '9'); -- CHRYSOBERYL
INSERT INTO `bcnm_loot` VALUES ('528', '654', '1000', '9'); -- DARKSTEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('528', '702', '500', '9'); -- EBONY_LOG
INSERT INTO `bcnm_loot` VALUES ('528', '810', '500', '9'); -- FLUORITE
INSERT INTO `bcnm_loot` VALUES ('528', '745', '500', '9'); -- GOLD_INGOT
INSERT INTO `bcnm_loot` VALUES ('528', '4173', '500', '9'); -- HI_RERAISER
INSERT INTO `bcnm_loot` VALUES ('528', '784', '500', '9'); -- JADEITE
INSERT INTO `bcnm_loot` VALUES ('528', '700', '500', '9'); -- MAHOGANY_LOG
INSERT INTO `bcnm_loot` VALUES ('528', '802', '500', '9'); -- MOONSTONE
INSERT INTO `bcnm_loot` VALUES ('528', '653', '500', '9'); -- MYTHRIL_INGOT
INSERT INTO `bcnm_loot` VALUES ('528', '797', '500', '9'); -- PAINITE
INSERT INTO `bcnm_loot` VALUES ('528', '769', '500', '9'); -- RED_ROCK
INSERT INTO `bcnm_loot` VALUES ('528', '652', '500', '9'); -- STEEL_INGOT
INSERT INTO `bcnm_loot` VALUES ('528', '803', '500', '9'); -- SUNSTONE
INSERT INTO `bcnm_loot` VALUES ('528', '773', '500', '9'); -- TRANSLUCENT_ROCK
INSERT INTO `bcnm_loot` VALUES ('528', '776', '500', '9'); -- WHITE_ROCK
INSERT INTO `bcnm_loot` VALUES ('528', '4175', '500', '9'); -- VILE_ELIXIR_P1
INSERT INTO `bcnm_loot` VALUES ('528', '805', '500', '9'); -- ZIRCON
-- #641 Bearclaw_Pinnacle: follow_the_white_rabbit (lootDropId 641)
INSERT INTO `bcnm_loot` VALUES ('641', '0', '9750', '0'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('641', '1842', '250', '0'); -- CLOUD_EVOKER
INSERT INTO `bcnm_loot` VALUES ('641', '0', '2500', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('641', '1769', '2500', '1'); -- SQUARE_OF_GALATEIA
INSERT INTO `bcnm_loot` VALUES ('641', '1764', '2500', '1'); -- SQUARE_OF_KEJUSU_SATIN
INSERT INTO `bcnm_loot` VALUES ('641', '1763', '2500', '1'); -- POT_OF_VIRIDIAN_URUSHI
INSERT INTO `bcnm_loot` VALUES ('641', '0', '5500', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('641', '18380', '800', '2'); -- MARTIAL_SWORD
INSERT INTO `bcnm_loot` VALUES ('641', '17798', '800', '2'); -- SHAMO
INSERT INTO `bcnm_loot` VALUES ('641', '15301', '800', '2'); -- VENTURERS_BELT
INSERT INTO `bcnm_loot` VALUES ('641', '14673', '700', '2'); -- SERENE_RING
INSERT INTO `bcnm_loot` VALUES ('641', '4748', '1400', '2'); -- SCROLL_OF_RAISE_III
INSERT INTO `bcnm_loot` VALUES ('641', '0', '5500', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('641', '18380', '800', '3'); -- MARTIAL_SWORD
INSERT INTO `bcnm_loot` VALUES ('641', '17798', '800', '3'); -- SHAMO
INSERT INTO `bcnm_loot` VALUES ('641', '15301', '800', '3'); -- VENTURERS_BELT
INSERT INTO `bcnm_loot` VALUES ('641', '14673', '700', '3'); -- SERENE_RING
INSERT INTO `bcnm_loot` VALUES ('641', '4748', '1400', '3'); -- SCROLL_OF_RAISE_III
-- #644 Bearclaw_Pinnacle: holy_cow (lootDropId 644)
INSERT INTO `bcnm_loot` VALUES ('644', '0', '9750', '0'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('644', '1842', '250', '0'); -- CLOUD_EVOKER
INSERT INTO `bcnm_loot` VALUES ('644', '0', '2500', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('644', '1762', '2500', '1'); -- PIECE_OF_CASSIA_LUMBER
INSERT INTO `bcnm_loot` VALUES ('644', '1767', '2500', '1'); -- SQUARE_OF_ELTORO_LEATHER
INSERT INTO `bcnm_loot` VALUES ('644', '1771', '2500', '1'); -- DRAGON_BONE
INSERT INTO `bcnm_loot` VALUES ('644', '0', '5500', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('644', '13648', '700', '2'); -- GIGANT_MANTLE
INSERT INTO `bcnm_loot` VALUES ('644', '13694', '800', '2'); -- PSILOS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('644', '17209', '800', '2'); -- MARTIAL_BOW
INSERT INTO `bcnm_loot` VALUES ('644', '18356', '800', '2'); -- MARTIAL_KNUCKLES
INSERT INTO `bcnm_loot` VALUES ('644', '4748', '1400', '2'); -- SCROLL_OF_RAISE_III
INSERT INTO `bcnm_loot` VALUES ('644', '0', '5500', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('644', '13648', '700', '3'); -- GIGANT_MANTLE
INSERT INTO `bcnm_loot` VALUES ('644', '13694', '800', '3'); -- PSILOS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('644', '17209', '800', '3'); -- MARTIAL_BOW
INSERT INTO `bcnm_loot` VALUES ('644', '18356', '800', '3'); -- MARTIAL_KNUCKLES
INSERT INTO `bcnm_loot` VALUES ('644', '4748', '1400', '3'); -- SCROLL_OF_RAISE_III
-- #674 Boneyard_Gully: sheep_in_antlions_clothing (lootDropId 674)
INSERT INTO `bcnm_loot` VALUES ('674', '0', '9750', '0'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('674', '1842', '250', '0'); -- CLOUD_EVOKER
INSERT INTO `bcnm_loot` VALUES ('674', '0', '1500', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('674', '1769', '2500', '1'); -- SQUARE_OF_GALATEIA
INSERT INTO `bcnm_loot` VALUES ('674', '1764', '2500', '1'); -- SQUARE_OF_KEJUSU_SATIN
INSERT INTO `bcnm_loot` VALUES ('674', '1763', '3500', '1'); -- POT_OF_VIRIDIAN_URUSHI
INSERT INTO `bcnm_loot` VALUES ('674', '0', '7500', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('674', '17829', '500', '2'); -- HAGUN
INSERT INTO `bcnm_loot` VALUES ('674', '17945', '500', '2'); -- MARTIAL_AXE
INSERT INTO `bcnm_loot` VALUES ('674', '17467', '500', '2'); -- MARTIAL_WAND
INSERT INTO `bcnm_loot` VALUES ('674', '13690', '500', '2'); -- FORAGERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('674', '13109', '500', '2'); -- HARMONIAS_TORQUE
INSERT INTO `bcnm_loot` VALUES ('674', '0', '7500', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('674', '17829', '500', '3'); -- HAGUN
INSERT INTO `bcnm_loot` VALUES ('674', '17945', '500', '3'); -- MARTIAL_AXE
INSERT INTO `bcnm_loot` VALUES ('674', '17467', '500', '3'); -- MARTIAL_WAND
INSERT INTO `bcnm_loot` VALUES ('674', '13690', '500', '3'); -- FORAGERS_MANTLE
INSERT INTO `bcnm_loot` VALUES ('674', '13109', '500', '3'); -- HARMONIAS_TORQUE
-- #675 Boneyard_Gully: shell_we_dance (lootDropId 675)
INSERT INTO `bcnm_loot` VALUES ('675', '1762', '3750', '0'); -- PIECE_OF_CASSIA_LUMBER
INSERT INTO `bcnm_loot` VALUES ('675', '1767', '3750', '0'); -- SQUARE_OF_ELTORO_LEATHER
INSERT INTO `bcnm_loot` VALUES ('675', '1771', '2500', '0'); -- DRAGON_BONE
INSERT INTO `bcnm_loot` VALUES ('675', '0', '9750', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('675', '1842', '250', '1'); -- CLOUD_EVOKER
INSERT INTO `bcnm_loot` VALUES ('675', '0', '2750', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('675', '18099', '1500', '2'); -- STONE_SPLITTER
INSERT INTO `bcnm_loot` VALUES ('675', '17365', '1500', '2'); -- FRENZY_FIFE
INSERT INTO `bcnm_loot` VALUES ('675', '18015', '1500', '2'); -- BLAU_DOLCH
INSERT INTO `bcnm_loot` VALUES ('675', '4990', '2750', '2'); -- SCROLL_OF_ARMYS_PAEON_V
INSERT INTO `bcnm_loot` VALUES ('675', '0', '2750', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('675', '18099', '1500', '3'); -- STONE_SPLITTER
INSERT INTO `bcnm_loot` VALUES ('675', '17365', '1500', '3'); -- FRENZY_FIFE
INSERT INTO `bcnm_loot` VALUES ('675', '18015', '1500', '3'); -- BLAU_DOLCH
INSERT INTO `bcnm_loot` VALUES ('675', '4990', '2750', '3'); -- SCROLL_OF_ARMYS_PAEON_V
-- #705 The_Shrouded_Maw: test_your_mite (lootDropId 705)
INSERT INTO `bcnm_loot` VALUES ('705', '0', '9750', '0'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('705', '1842', '250', '0'); -- CLOUD_EVOKER
INSERT INTO `bcnm_loot` VALUES ('705', '0', '5000', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('705', '14766', '2500', '1'); -- GEIST_EARRING
INSERT INTO `bcnm_loot` VALUES ('705', '15432', '2500', '1'); -- QUICK_BELT
INSERT INTO `bcnm_loot` VALUES ('705', '0', '3500', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('705', '13550', '2000', '2'); -- CROSSBOWMANS_RING
INSERT INTO `bcnm_loot` VALUES ('705', '14675', '1500', '2'); -- WOODSMAN_RING
INSERT INTO `bcnm_loot` VALUES ('705', '13549', '3000', '2'); -- ETHER_RING
-- #738 Mine_Shaft_2716: bionic_bug (lootDropId 738)
INSERT INTO `bcnm_loot` VALUES ('738', '1771', '3334', '0'); -- DRAGON_BONE
INSERT INTO `bcnm_loot` VALUES ('738', '1762', '3333', '0'); -- PIECE_OF_CASSIA_LUMBER
INSERT INTO `bcnm_loot` VALUES ('738', '1767', '3333', '0'); -- SQUARE_OF_ELTORO_LEATHER
INSERT INTO `bcnm_loot` VALUES ('738', '0', '9750', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('738', '1842', '250', '1'); -- CLOUD_EVOKER
INSERT INTO `bcnm_loot` VALUES ('738', '0', '6250', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('738', '13695', '750', '2'); -- COMMANDERS_CAPE
INSERT INTO `bcnm_loot` VALUES ('738', '15195', '1000', '2'); -- FAERIE_HAIRPIN
INSERT INTO `bcnm_loot` VALUES ('738', '18009', '750', '2'); -- MARTIAL_KNIFE
INSERT INTO `bcnm_loot` VALUES ('738', '18056', '750', '2'); -- MARTIAL_SCYTHE
INSERT INTO `bcnm_loot` VALUES ('738', '4748', '500', '2'); -- SCROLL_OF_RAISE_III
INSERT INTO `bcnm_loot` VALUES ('738', '0', '6250', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('738', '13695', '750', '3'); -- COMMANDERS_CAPE
INSERT INTO `bcnm_loot` VALUES ('738', '15195', '1000', '3'); -- FAERIE_HAIRPIN
INSERT INTO `bcnm_loot` VALUES ('738', '18009', '750', '3'); -- MARTIAL_KNIFE
INSERT INTO `bcnm_loot` VALUES ('738', '18056', '750', '3'); -- MARTIAL_SCYTHE
INSERT INTO `bcnm_loot` VALUES ('738', '4748', '500', '3'); -- SCROLL_OF_RAISE_III
-- #769 Spire_of_Holla: simulant (lootDropId 769)
INSERT INTO `bcnm_loot` VALUES ('769', '0', '200', '0'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('769', '5286', '100', '0'); -- CLUSTER_OF_BURNING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5287', '100', '0'); -- CLUSTER_OF_BITTER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5288', '100', '0'); -- CLUSTER_OF_FLEETING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5289', '100', '0'); -- CLUSTER_OF_PROFANE_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5290', '100', '0'); -- CLUSTER_OF_STARTLING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5291', '100', '0'); -- CLUSTER_OF_SOMBER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5292', '100', '0'); -- CLUSTER_OF_RADIANT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5293', '100', '0'); -- CLUSTER_OF_MALEVOLENT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '0', '200', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('769', '5286', '100', '1'); -- CLUSTER_OF_BURNING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5287', '100', '1'); -- CLUSTER_OF_BITTER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5288', '100', '1'); -- CLUSTER_OF_FLEETING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5289', '100', '1'); -- CLUSTER_OF_PROFANE_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5290', '100', '1'); -- CLUSTER_OF_STARTLING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5291', '100', '1'); -- CLUSTER_OF_SOMBER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5292', '100', '1'); -- CLUSTER_OF_RADIANT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5293', '100', '1'); -- CLUSTER_OF_MALEVOLENT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '0', '200', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('769', '5286', '100', '2'); -- CLUSTER_OF_BURNING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5287', '100', '2'); -- CLUSTER_OF_BITTER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5288', '100', '2'); -- CLUSTER_OF_FLEETING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5289', '100', '2'); -- CLUSTER_OF_PROFANE_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5290', '100', '2'); -- CLUSTER_OF_STARTLING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5291', '100', '2'); -- CLUSTER_OF_SOMBER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5292', '100', '2'); -- CLUSTER_OF_RADIANT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '5293', '100', '2'); -- CLUSTER_OF_MALEVOLENT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('769', '0', '500', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('769', '1798', '100', '3'); -- VERNAL_VISION
INSERT INTO `bcnm_loot` VALUES ('769', '1799', '100', '3'); -- PUNCTILIOUS_VISION
INSERT INTO `bcnm_loot` VALUES ('769', '1802', '100', '3'); -- AUDACIOUS_VISION
INSERT INTO `bcnm_loot` VALUES ('769', '1807', '100', '3'); -- VIVID_VISION
INSERT INTO `bcnm_loot` VALUES ('769', '1810', '100', '3'); -- ENDEARING_VISION
-- #833 Spire_of_Mea: playing_host (lootDropId 833)
INSERT INTO `bcnm_loot` VALUES ('833', '0', '200', '0'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('833', '5286', '100', '0'); -- CLUSTER_OF_BURNING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5287', '100', '0'); -- CLUSTER_OF_BITTER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5288', '100', '0'); -- CLUSTER_OF_FLEETING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5289', '100', '0'); -- CLUSTER_OF_PROFANE_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5290', '100', '0'); -- CLUSTER_OF_STARTLING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5291', '100', '0'); -- CLUSTER_OF_SOMBER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5292', '100', '0'); -- CLUSTER_OF_RADIANT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5293', '100', '0'); -- CLUSTER_OF_MALEVOLENT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '0', '200', '1'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('833', '5286', '100', '1'); -- CLUSTER_OF_BURNING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5287', '100', '1'); -- CLUSTER_OF_BITTER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5288', '100', '1'); -- CLUSTER_OF_FLEETING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5289', '100', '1'); -- CLUSTER_OF_PROFANE_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5290', '100', '1'); -- CLUSTER_OF_STARTLING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5291', '100', '1'); -- CLUSTER_OF_SOMBER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5292', '100', '1'); -- CLUSTER_OF_RADIANT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5293', '100', '1'); -- CLUSTER_OF_MALEVOLENT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '0', '200', '2'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('833', '5286', '100', '2'); -- CLUSTER_OF_BURNING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5287', '100', '2'); -- CLUSTER_OF_BITTER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5288', '100', '2'); -- CLUSTER_OF_FLEETING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5289', '100', '2'); -- CLUSTER_OF_PROFANE_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5290', '100', '2'); -- CLUSTER_OF_STARTLING_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5291', '100', '2'); -- CLUSTER_OF_SOMBER_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5292', '100', '2'); -- CLUSTER_OF_RADIANT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '5293', '100', '2'); -- CLUSTER_OF_MALEVOLENT_MEMORIES
INSERT INTO `bcnm_loot` VALUES ('833', '0', '500', '3'); -- NONE
INSERT INTO `bcnm_loot` VALUES ('833', '1801', '100', '3'); -- SOLEMN_VISION
INSERT INTO `bcnm_loot` VALUES ('833', '1804', '100', '3'); -- VALIANT_VISION
INSERT INTO `bcnm_loot` VALUES ('833', '1806', '100', '3'); -- PRETENTIOUS_VISION
INSERT INTO `bcnm_loot` VALUES ('833', '1809', '100', '3'); -- MALICIOUS_VISION
INSERT INTO `bcnm_loot` VALUES ('833', '1812', '100', '3'); -- PRISTINE_VISION
INSERT INTO `bcnm_loot` VALUES ('180','4748','271','2');
