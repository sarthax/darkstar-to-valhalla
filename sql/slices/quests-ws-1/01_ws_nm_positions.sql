-- Additive position fixes for weaponskill-trial Annals NMs that previously sat at (0,0,0).
-- Coordinates taken from the matching ??? (qm) rows in sql/npc_list.sql (same targets LSB ee1f794 uses).
UPDATE `mob_spawn_points` SET `pos_x`=107.092, `pos_y`=0.677, `pos_z`=-125.28 WHERE `mobid`=17498565 AND `pos_x`=0 AND `pos_y`=0 AND `pos_z`=0; -- Water_Leaper
-- Mokumokuren already had a distant spawn; move to the Annals ??? (npc_list qm2) used by Souls in Shadow.
UPDATE `mob_spawn_points` SET `pos_x`=117.899, `pos_y`=35.892, `pos_z`=-280.779, `pos_rot`=127 WHERE `mobid`=17433006; -- Mokumokuren
UPDATE `mob_spawn_points` SET `pos_x`=-144.856, `pos_y`=1.935, `pos_z`=446.109 WHERE `mobid`=17629645 AND `pos_x`=0 AND `pos_y`=0 AND `pos_z`=0; -- Girtablulu
UPDATE `mob_spawn_points` SET `pos_x`=218.242, `pos_y`=-8.107, `pos_z`=205.827 WHERE `mobid`=17428817 AND `pos_x`=0 AND `pos_y`=0 AND `pos_z`=0; -- Yallery_Brown
UPDATE `mob_spawn_points` SET `pos_x`=-659.294, `pos_y`=0.237, `pos_z`=-338.234 WHERE `mobid`=17289656 AND `pos_x`=0 AND `pos_y`=0 AND `pos_z`=0; -- Maharaja
UPDATE `mob_spawn_points` SET `pos_x`=20.0, `pos_y`=17.0, `pos_z`=-140.0 WHERE `mobid`=17461479 AND `pos_x`=0 AND `pos_y`=0 AND `pos_z`=0; -- Bodach
UPDATE `mob_spawn_points` SET `pos_x`=-156.929, `pos_y`=-7.999, `pos_z`=198.128 WHERE `mobid`=17240424 AND `pos_x`=0 AND `pos_y`=0 AND `pos_z`=0; -- Stolas
UPDATE `mob_spawn_points` SET `pos_x`=197.329, `pos_y`=-8.086, `pos_z`=-27.451 WHERE `mobid`=17277126 AND `pos_x`=0 AND `pos_y`=0 AND `pos_z`=0; -- Eldhrimnir
