-- Striking a Balance: Al Zahbi ??? (blank_striking_a_balance)
-- Sources:
--   NPC id / script / coords → LSB ee1f794 data/zones/al_zahbi/npcs.yaml (16974404)
--   Look model 52 / entityFlags 3 match blank_transformations pattern in sql/npc_list.sql
-- Zone 48 target 580 (<0x400). Absent from Valhalla npc_list prior to this slice.

INSERT INTO `npc_list` VALUES (16974404,'blank_striking_a_balance','',34,-42.600,0.000,8.942,32775,40,40,0,0,0,0,3,0x0000340000000000000000000000000000000000,0,'TOAU',1)
ON DUPLICATE KEY UPDATE
  `name`=VALUES(`name`),
  `pos_rot`=VALUES(`pos_rot`),
  `pos_x`=VALUES(`pos_x`),
  `pos_y`=VALUES(`pos_y`),
  `pos_z`=VALUES(`pos_z`),
  `flag`=VALUES(`flag`),
  `entityFlags`=VALUES(`entityFlags`),
  `look`=VALUES(`look`),
  `content_tag`=VALUES(`content_tag`);
