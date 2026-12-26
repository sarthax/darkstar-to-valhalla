-----------------------------------
-- Records of Eminence objectives (first slice: tutorial and kill objectives)
--
-- Generated: rules from LandSandBoat scripts/globals/roe_records.lua, goal/sparks/exp
-- from the client's objective table. Not yet included: objectives that need mob names,
-- families or ids, Unity, timed/daily/weekly objectives, and non-kill triggers.
-----------------------------------

roeRecords =
{
    [1] = { goal = 1, reward = { sparks = 100, exp = 300, item = { 4376, 6 }, keyItem = 2466 } }, -- First Step Forward
    [2] = { goal = 1, trigger = 1, reward = { sparks = 100, exp = 500 } }, -- Vanquish 1 Enemy
    [3] = { goal = 1, reward = { sparks = 100, exp = 500 } }, -- Undertake a FoV Training Regime
    [4] = { goal = 1, reward = { sparks = 100, exp = 500 } }, -- Heal without magic
    [11] = { goal = 1, reward = { sparks = 100, exp = 500 } }, -- Undertake a GoV Training Regime
    [12] = { goal = 200, trigger = 1, repeatable = true, mobXP = true, reward = { sparks = 1000, exp = 5000 } }, -- Vanquish Multiple Enemies I - 200
    [13] = { goal = 500, trigger = 1, mobXP = true, reward = { sparks = 2000, exp = 6000, item = { 6180, 1 } } }, -- Vanquish Multiple Enemies II - 500
    [14] = { goal = 750, trigger = 1, mobXP = true, reward = { sparks = 5000, exp = 10000, item = { 6183, 1 } } }, -- Vanquish Multiple Enemies III - 750
    [15] = { goal = 200, trigger = 1, mobXP = true, levelSync = true, reward = { sparks = 2000, exp = 6000 } }, -- Level Sync to Vanquish I
    [117] = { goal = 20, trigger = 1, repeatable = true, mobXP = true, levelSync = true, reward = { sparks = 200, exp = 600 } }, -- Level Sync to Vanquish II
    [215] = { goal = 10, trigger = 1, repeatable = true, zone = { [100] = true }, reward = { sparks = 10, exp = 500, item = { 4439, 1 } } }, -- Conflict: West Ronfaure
    [217] = { goal = 10, trigger = 1, repeatable = true, zone = { [101] = true }, reward = { sparks = 10, exp = 500, item = { 12577, 1 } } }, -- Conflict: East Ronfaure
    [219] = { goal = 10, trigger = 1, repeatable = true, zone = { [140] = true }, reward = { sparks = 10, exp = 500, item = { 13331, 1 } } }, -- Conflict: Ghelsba Outpost
    [221] = { goal = 10, trigger = 1, repeatable = true, zone = { [141] = true }, reward = { sparks = 10, exp = 500, item = { 13333, 1 } } }, -- Conflict: Fort Ghelsba
    [223] = { goal = 10, trigger = 1, repeatable = true, zone = { [142] = true }, reward = { sparks = 10, exp = 500, item = { 13336, 1 } } }, -- Conflict: Yughott Grotto
    [225] = { goal = 10, trigger = 1, repeatable = true, zone = { [190] = true }, reward = { sparks = 10, exp = 100, item = { 13443, 1 } } }, -- Conflict: King Ranperre's Tomb
    [227] = { goal = 10, trigger = 1, repeatable = true, zone = { [167] = true }, reward = { sparks = 15, exp = 100, item = { 11532, 1 } } }, -- Conflict: Bostaunieux Oubliette
    [229] = { goal = 10, trigger = 1, repeatable = true, zone = { [103] = true }, reward = { sparks = 11, exp = 550, item = { 13456, 1 } } }, -- Conflict: Valkurm Dunes
    [231] = { goal = 10, trigger = 1, repeatable = true, zone = { [108] = true }, reward = { sparks = 11, exp = 550, item = { 13472, 1 } } }, -- Conflict: Konschtat Highlands
    [233] = { goal = 10, trigger = 1, repeatable = true, zone = { [196] = true }, reward = { sparks = 11, exp = 100, item = { 13471, 1 } } }, -- Conflict: Gusgen Mines
    [235] = { goal = 10, trigger = 1, repeatable = true, zone = { [102] = true }, reward = { sparks = 11, exp = 550, item = { 13444, 1 } } }, -- Conflict: La Theine Plateau
    [237] = { goal = 10, trigger = 1, repeatable = true, zone = { [193] = true }, reward = { sparks = 12, exp = 100, item = { 13470, 1 } } }, -- Conflict: Ordelle's Caves
    [239] = { goal = 10, trigger = 1, repeatable = true, zone = { [104] = true }, reward = { sparks = 12, exp = 600, item = { 4381, 12 } } }, -- Conflict: Jugner Forest
    [241] = { goal = 10, trigger = 1, repeatable = true, zone = { [105] = true }, reward = { sparks = 13, exp = 650, item = { 13685, 1 } } }, -- Conflict: Batallia Downs
    [243] = { goal = 10, trigger = 1, repeatable = true, zone = { [195] = true }, reward = { sparks = 14, exp = 100, item = { 13198, 1 } } }, -- Conflict: The Eldieme Necropolis
    [245] = { goal = 10, trigger = 1, repeatable = true, zone = { [149] = true }, reward = { sparks = 13, exp = 650, item = { 12554, 1 } } }, -- Conflict: Davoi
    [247] = { goal = 10, trigger = 1, repeatable = true, zone = { [106] = true }, reward = { sparks = 10, exp = 500, item = { 4488, 1 } } }, -- Conflict: North Gustaberg
    [249] = { goal = 10, trigger = 1, repeatable = true, zone = { [107] = true }, reward = { sparks = 10, exp = 500, item = { 12592, 1 } } }, -- Conflict: South Gustaberg
    [251] = { goal = 10, trigger = 1, repeatable = true, zone = { [172] = true }, reward = { sparks = 10, exp = 100, item = { 13335, 1 } } }, -- Conflict: Zeruhn Mines
    [252] = { goal = 10, trigger = 1, repeatable = true, zone = { [143] = true }, reward = { sparks = 10, exp = 500, item = { 13330, 1 } } }, -- Conflict: Palborough Mines
    [254] = { goal = 10, trigger = 1, repeatable = true, zone = { [191] = true }, reward = { sparks = 10, exp = 100, item = { 13473, 1 } } }, -- Conflict: Dangruf Wadi
    [256] = { goal = 10, trigger = 1, repeatable = true, zone = { [109] = true }, reward = { sparks = 12, exp = 600, item = { 5721, 12 } } }, -- Conflict: Pashhow Marshlands
    [258] = { goal = 10, trigger = 1, repeatable = true, zone = { [110] = true }, reward = { sparks = 13, exp = 650, item = { 15487, 1 } } }, -- Conflict: Rolanberry Fields
    [260] = { goal = 10, trigger = 1, repeatable = true, zone = { [197] = true }, reward = { sparks = 14, exp = 100, item = { 13271, 1 } } }, -- Conflict: Crawler's Nest
    [262] = { goal = 10, trigger = 1, repeatable = true, zone = { [147] = true }, reward = { sparks = 13, exp = 650, item = { 13703, 1 } } }, -- Conflict: Beadeaux
    [264] = { goal = 10, trigger = 1, repeatable = true, zone = { [115] = true }, reward = { sparks = 10, exp = 500, item = { 4498, 1 } } }, -- Conflict: West Sarutabaruta
    [266] = { goal = 10, trigger = 1, repeatable = true, zone = { [116] = true }, reward = { sparks = 10, exp = 500, item = { 12601, 1 } } }, -- Conflict: East Sarutabaruta
    [268] = { goal = 10, trigger = 1, repeatable = true, zone = { [145] = true }, reward = { sparks = 10, exp = 500, item = { 13337, 1 } } }, -- Conflict: Giddeus
    [270] = { goal = 10, trigger = 1, repeatable = true, zone = { [169] = true }, reward = { sparks = 15, exp = 100, item = { 13586, 1 } } }, -- Conflict: Toraimarai Canal
    [272] = { goal = 10, trigger = 1, repeatable = true, zone = { [192] = true }, reward = { sparks = 10, exp = 100, item = { 13332, 1 } } }, -- Conflict: Inner Horutoto Ruins
    [274] = { goal = 10, trigger = 1, repeatable = true, zone = { [194] = true }, reward = { sparks = 10, exp = 100, item = { 13334, 1 } } }, -- Conflict: Outer Horutoto Ruins
    [276] = { goal = 10, trigger = 1, repeatable = true, zone = { [118] = true }, reward = { sparks = 12, exp = 600, item = { 13474, 1 } } }, -- Conflict: Buburimu Peninsula
    [278] = { goal = 10, trigger = 1, repeatable = true, zone = { [117] = true }, reward = { sparks = 11, exp = 550, item = { 13468, 1 } } }, -- Conflict: Tahrongi Canyon
    [280] = { goal = 10, trigger = 1, repeatable = true, zone = { [198] = true }, reward = { sparks = 12, exp = 100, item = { 13321, 1 } } }, -- Conflict: Maze of Shakhrami
    [282] = { goal = 10, trigger = 1, repeatable = true, zone = { [119] = true }, reward = { sparks = 12, exp = 600, item = { 4413, 12 } } }, -- Conflict: Meriphataud Mountains
    [284] = { goal = 10, trigger = 1, repeatable = true, zone = { [120] = true }, reward = { sparks = 13, exp = 650, item = { 13577, 1 } } }, -- Conflict: Sauromugue Champaign
    [286] = { goal = 10, trigger = 1, repeatable = true, zone = { [200] = true }, reward = { sparks = 14, exp = 100, item = { 15907, 1 } } }, -- Conflict: Garlaige Citadel
    [288] = { goal = 10, trigger = 1, repeatable = true, zone = { [151] = true }, reward = { sparks = 13, exp = 650, item = { 13723, 1 } } }, -- Conflict: Castle Oztroja
    [290] = { goal = 10, trigger = 1, repeatable = true, zone = { [111] = true }, reward = { sparks = 14, exp = 700, item = { 16261, 1 } } }, -- Conflict: Beaucedine Glacier
    [292] = { goal = 10, trigger = 1, repeatable = true, zone = { [166] = true }, reward = { sparks = 11, exp = 100, item = { 13323, 1 } } }, -- Conflict: Ranguemont Pass
    [294] = { goal = 10, trigger = 1, repeatable = true, zone = { [204] = true }, reward = { sparks = 14, exp = 100, item = { 13324, 1 } } }, -- Conflict: Fei'Yin
    [296] = { goal = 10, trigger = 1, repeatable = true, zone = { [112] = true }, reward = { sparks = 14, exp = 700, item = { 13315, 1 } } }, -- Conflict: Xarcabard
    [298] = { goal = 10, trigger = 1, repeatable = true, zone = { [161] = true }, reward = { sparks = 15, exp = 750, item = { 13688, 1 } } }, -- Conflict: Castle Zvahl Baileys
    [300] = { goal = 10, trigger = 1, repeatable = true, zone = { [162] = true }, reward = { sparks = 15, exp = 750, item = { 13689, 1 } } }, -- Conflict: Castle Zvahl Keep
    [302] = { goal = 10, trigger = 1, repeatable = true, zone = { [126] = true }, reward = { sparks = 13, exp = 650, item = { 16301, 1 } } }, -- Conflict: Qufim Island
    [304] = { goal = 10, trigger = 1, repeatable = true, zone = { [184] = true }, reward = { sparks = 13, exp = 100, item = { 5147, 12 } } }, -- Conflict: Lower Delkfutt's Tower
    [306] = { goal = 10, trigger = 1, repeatable = true, zone = { [157] = true }, reward = { sparks = 13, exp = 100, item = { 5149, 12 } } }, -- Conflict: Middle Delkfutt's Tower
    [308] = { goal = 10, trigger = 1, repeatable = true, zone = { [158] = true }, reward = { sparks = 14, exp = 100, item = { 5757, 12 } } }, -- Conflict: Upper Delkfutt's Tower
    [380] = { goal = 10, trigger = 1, repeatable = true, zone = { [127] = true }, reward = { sparks = 14, exp = 100, item = { 4398, 12 } } }, -- Conflict: Behemoth's Dominion
    [386] = { goal = 1, reward = { sparks = 500, exp = 2500 } }, -- Telepoint Pilgrimage (hand-added, see nantoto.lua)
    [387] = { goal = 10, trigger = 1, zone = { [195] = true }, mobFamily = { [221] = true }, reward = { sparks = 500, exp = 2500 } }, -- Culling the Darkness (hand-added, see nantoto.lua)
    [388] = { goal = 1, reward = { sparks = 3, exp = 10 } }, -- Petals of Recollection (hand-added, see items/ouka_ranman.lua)
    [527] = { goal = 1, trigger = 1, zone = { [151] = true }, mobName = { ['Yagudo_High_Priest'] = true }, reward = { sparks = 500, exp = 2500 } }, -- Grudge (hand-added, see nantoto.lua)
    [390] = { goal = 10, trigger = 1, repeatable = true, zone = { [121] = true }, reward = { sparks = 12, exp = 600, item = { 4151, 12 } } }, -- Conflict: Sanctuary of Zi'Tah
    [392] = { goal = 10, trigger = 1, repeatable = true, zone = { [122] = true }, reward = { sparks = 16, exp = 800, item = { 4156, 12 } } }, -- Conflict: Ro'Maeve
    [394] = { goal = 10, trigger = 1, repeatable = true, zone = { [153] = true }, reward = { sparks = 16, exp = 100, item = { 4166, 12 } } }, -- Conflict: Boyahda Tree
    [396] = { goal = 10, trigger = 1, repeatable = true, zone = { [154] = true }, reward = { sparks = 17, exp = 850, item = { 4136, 1 } } }, -- Conflict: Dragon's Aery
    [398] = { goal = 10, trigger = 1, repeatable = true, zone = { [114] = true }, reward = { sparks = 13, exp = 650, item = { 4164, 12 } } }, -- Conflict: Eastern Altepa Desert
    [400] = { goal = 10, trigger = 1, repeatable = true, zone = { [125] = true }, reward = { sparks = 14, exp = 700, item = { 4165, 12 } } }, -- Conflict: Western Altepa Desert
    [402] = { goal = 10, trigger = 1, repeatable = true, zone = { [208] = true }, reward = { sparks = 15, exp = 100, item = { 13637, 1 } } }, -- Conflict: Quicksand Caves
    [404] = { goal = 10, trigger = 1, repeatable = true, zone = { [212] = true }, reward = { sparks = 16, exp = 100, item = { 13579, 1 } } }, -- Conflict: Gustav Tunnel
    [406] = { goal = 10, trigger = 1, repeatable = true, zone = { [174] = true }, reward = { sparks = 14, exp = 100, item = { 16233, 1 } } }, -- Conflict: Kuftal Tunnel
    [408] = { goal = 10, trigger = 1, repeatable = true, zone = { [113] = true }, reward = { sparks = 16, exp = 800, item = { 16263, 1 } } }, -- Conflict: Cape Terrigan
    [410] = { goal = 10, trigger = 1, repeatable = true, zone = { [128] = true }, reward = { sparks = 16, exp = 800, item = { 13108, 1 } } }, -- Conflict: Valley of Sorrows
    [412] = { goal = 10, trigger = 1, repeatable = true, zone = { [123] = true }, reward = { sparks = 13, exp = 650, item = { 13125, 1 } } }, -- Conflict: Yuhtunga Jungle
    [414] = { goal = 10, trigger = 1, repeatable = true, zone = { [176] = true }, reward = { sparks = 13, exp = 100, item = { 13207, 1 } } }, -- Conflict: Sea Serpent Grotto
    [416] = { goal = 10, trigger = 1, repeatable = true, zone = { [124] = true }, reward = { sparks = 13, exp = 650, item = { 13273, 1 } } }, -- Conflict: Yhoator Jungle
    [418] = { goal = 10, trigger = 1, repeatable = true, zone = { [159] = true }, reward = { sparks = 15, exp = 100, item = { 15913, 1 } } }, -- Conflict: Temple of Uggalepih
    [420] = { goal = 10, trigger = 1, repeatable = true, zone = { [160] = true }, reward = { sparks = 16, exp = 100, item = { 13208, 1 } } }, -- Conflict: Den of Rancor
    [422] = { goal = 10, trigger = 1, repeatable = true, zone = { [205] = true }, reward = { sparks = 16, exp = 100, item = { 13344, 1 } } }, -- Conflict: Ifrit's Cauldron
    [424] = { goal = 10, trigger = 1, repeatable = true, zone = { [130] = true }, reward = { sparks = 70, exp = 850, item = { 13346, 1 } } }, -- Conflict: Ru'Aun Gardens
    [426] = { goal = 10, trigger = 1, repeatable = true, zone = { [177] = true }, reward = { sparks = 70, exp = 100, item = { 13348, 1 } } }, -- Conflict: Ve'Lugannon Palace
    [428] = { goal = 10, trigger = 1, repeatable = true, zone = { [178] = true }, reward = { sparks = 70, exp = 100, item = { 13343, 1 } } }, -- Conflict: Shrine of Ru'Avitau
    [430] = { goal = 10, trigger = 1, repeatable = true, zone = { [213] = true }, reward = { sparks = 14, exp = 700, item = { 13345, 1 } } }, -- Conflict: Labyrinth of Onzozo
    [432] = { goal = 10, trigger = 1, repeatable = true, zone = { [173] = true }, reward = { sparks = 12, exp = 600, item = { 13347, 1 } } }, -- Conflict: Korroloka Tunnel
    [434] = { goal = 10, trigger = 1, repeatable = true, zone = { [11] = true }, reward = { sparks = 13, exp = 650, item = { 13350, 1 } } }, -- Conflict: Oldton Movalpolos
    [436] = { goal = 10, trigger = 1, repeatable = true, zone = { [12] = true }, reward = { sparks = 16, exp = 800, item = { 13349, 1 } } }, -- Conflict: Newton Movalpolos
    [438] = { goal = 10, trigger = 1, repeatable = true, zone = { [24] = true }, reward = { sparks = 13, exp = 650, item = { 14725, 1 } } }, -- Conflict: Lufaise Meadows
    [440] = { goal = 10, trigger = 1, repeatable = true, zone = { [25] = true }, reward = { sparks = 13, exp = 650, item = { 13417, 1 } } }, -- Conflict: Misareaux Coast
    [442] = { goal = 10, trigger = 1, repeatable = true, zone = { [27] = true }, reward = { sparks = 13, exp = 650, item = { 13325, 1 } } }, -- Conflict: Phomiuna Aqueducts
    [444] = { goal = 10, trigger = 1, repeatable = true, zone = { [30] = true }, reward = { sparks = 13, exp = 650, item = { 13461, 1 } } }, -- Conflict: Riverne - Site #A01
    [446] = { goal = 10, trigger = 1, repeatable = true, zone = { [29] = true }, reward = { sparks = 14, exp = 700, item = { 15813, 1 } } }, -- Conflict: Riverne - Site #B01
    [448] = { goal = 10, trigger = 1, repeatable = true, zone = { [28] = true }, reward = { sparks = 14, exp = 700, item = { 13485, 1 } } }, -- Conflict: Sacrarium
    [450] = { goal = 10, trigger = 1, repeatable = true, zone = { [16] = true }, reward = { sparks = 12, exp = 600, item = { 13487, 1 } } }, -- Conflict: Promyvion - Holla
    [452] = { goal = 10, trigger = 1, repeatable = true, zone = { [18] = true }, reward = { sparks = 12, exp = 600, item = { 13489, 1 } } }, -- Conflict: Promyvion - Dem
    [454] = { goal = 10, trigger = 1, repeatable = true, zone = { [20] = true }, reward = { sparks = 12, exp = 600, item = { 13484, 1 } } }, -- Conflict: Promyvion - Mea
    [456] = { goal = 10, trigger = 1, repeatable = true, zone = { [22] = true }, reward = { sparks = 14, exp = 700, item = { 13486, 1 } } }, -- Conflict: Promyvion - Vahzl
    [458] = { goal = 10, trigger = 1, repeatable = true, zone = { [33] = true }, reward = { sparks = 70, exp = 850, item = { 13488, 1 } } }, -- Conflict: Al'Taieu
    [460] = { goal = 10, trigger = 1, repeatable = true, zone = { [34] = true }, reward = { sparks = 70, exp = 850, item = { 13491, 1 } } }, -- Conflict: Grand Palace of Hu'Xzoi
    [462] = { goal = 10, trigger = 1, repeatable = true, zone = { [35] = true }, reward = { sparks = 80, exp = 900, item = { 17285, 1 } } }, -- Conflict: Garden of Ru'Hmet
    [464] = { goal = 10, trigger = 1, repeatable = true, zone = { [2] = true }, reward = { sparks = 11, exp = 550, item = { 13490, 1 } } }, -- Conflict: Carpenters' Landing
    [468] = { goal = 10, trigger = 1, repeatable = true, zone = { [4] = true }, reward = { sparks = 13, exp = 650, item = { 13546, 1 } } }, -- Conflict: Bibiki Bay
    [472] = { goal = 10, trigger = 1, repeatable = true, zone = { [7] = true }, reward = { sparks = 13, exp = 650, item = { 13464, 1 } } }, -- Conflict: Attohwa Chasm
    [474] = { goal = 10, trigger = 1, repeatable = true, zone = { [9] = true }, reward = { sparks = 14, exp = 700, item = { 13445, 1 } } }, -- Conflict: Pso'Xja
    [476] = { goal = 10, trigger = 1, repeatable = true, zone = { [5] = true }, reward = { sparks = 16, exp = 800, item = { 13591, 1 } } }, -- Conflict: Uleguerand Range
    [533] = { goal = 10, trigger = 1, repeatable = true, zone = { [52] = true }, reward = { sparks = 60, exp = 800, item = { 12324, 1 } } }, -- Conflict: Bhaflau Thickets
    [535] = { goal = 10, trigger = 1, repeatable = true, zone = { [65] = true }, reward = { sparks = 70, exp = 850, item = { 12309, 1 } } }, -- Conflict: Mamook
    [537] = { goal = 10, trigger = 1, repeatable = true, zone = { [51] = true }, reward = { sparks = 60, exp = 800, item = { 13275, 1 } } }, -- Conflict: Wajaom Woodlands
    [539] = { goal = 10, trigger = 1, repeatable = true, zone = { [68] = true }, reward = { sparks = 60, exp = 800, item = { 13197, 1 } } }, -- Conflict: Aydeewa Subterrane
    [541] = { goal = 10, trigger = 1, repeatable = true, zone = { [62] = true }, reward = { sparks = 70, exp = 850, item = { 15890, 1 } } }, -- Conflict: Halvung
    [543] = { goal = 10, trigger = 1, repeatable = true, zone = { [61] = true }, reward = { sparks = 70, exp = 850, item = { 13629, 1 } } }, -- Conflict: Mount Zhayolm
    [545] = { goal = 10, trigger = 1, repeatable = true, zone = { [79] = true }, reward = { sparks = 60, exp = 800, item = { 13212, 1 } } }, -- Conflict: Caedarva Mire
    [547] = { goal = 10, trigger = 1, repeatable = true, zone = { [54] = true }, reward = { sparks = 70, exp = 850, item = { 16235, 1 } } }, -- Conflict: Arrapago Reef
    [549] = { goal = 10, trigger = 1, repeatable = true, zone = { [72] = true }, reward = { sparks = 70, exp = 850, item = { 13587, 1 } } }, -- Conflict: Alzadaal Undersea Ruins
    [553] = { goal = 10, trigger = 1, repeatable = true, zone = { [81] = true }, reward = { sparks = 11, exp = 550, item = { 13092, 1 } } }, -- Conflict: East Ronfaure [S]
    [555] = { goal = 10, trigger = 1, repeatable = true, zone = { [82] = true }, reward = { sparks = 14, exp = 700, item = { 12311, 1 } } }, -- Conflict: Jugner Forest [S]
    [557] = { goal = 10, trigger = 1, repeatable = true, zone = { [84] = true }, reward = { sparks = 12, exp = 600, item = { 13087, 1 } } }, -- Conflict: Batallia Downs [S]
    [559] = { goal = 10, trigger = 1, repeatable = true, zone = { [85] = true }, reward = { sparks = 70, exp = 850, item = { 13329, 1 } } }, -- Conflict: La Vaule [S]
    [561] = { goal = 10, trigger = 1, repeatable = true, zone = { [175] = true }, reward = { sparks = 16, exp = 800, item = { 16231, 1 } } }, -- Conflict: The Eldieme Necropolis [S]
    [563] = { goal = 10, trigger = 1, repeatable = true, zone = { [88] = true }, reward = { sparks = 11, exp = 550, item = { 13088, 1 } } }, -- Conflict: North Gustaberg [S]
    [565] = { goal = 10, trigger = 1, repeatable = true, zone = { [89] = true }, reward = { sparks = 13, exp = 650, item = { 13316, 1 } } }, -- Conflict: Grauberg [S]
    [567] = { goal = 10, trigger = 1, repeatable = true, zone = { [83] = true }, reward = { sparks = 13, exp = 650, item = { 14727, 1 } } }, -- Conflict: Vunkerl Inlet [S]
    [569] = { goal = 10, trigger = 1, repeatable = true, zone = { [90] = true }, reward = { sparks = 16, exp = 800, item = { 13312, 1 } } }, -- Conflict: Pashhow Marshlands [S]
    [571] = { goal = 10, trigger = 1, repeatable = true, zone = { [91] = true }, reward = { sparks = 13, exp = 650, item = { 12308, 1 } } }, -- Conflict: Rolanberry Fields [S]
    [573] = { goal = 10, trigger = 1, repeatable = true, zone = { [92] = true }, reward = { sparks = 70, exp = 850, item = { 15991, 1 } } }, -- Conflict: Beadeaux [S]
    [575] = { goal = 10, trigger = 1, repeatable = true, zone = { [171] = true }, reward = { sparks = 16, exp = 800, item = { 15993, 1 } } }, -- Conflict: Crawlers' Nest [S]
    [577] = { goal = 10, trigger = 1, repeatable = true, zone = { [95] = true }, reward = { sparks = 11, exp = 550, item = { 13079, 1 } } }, -- Conflict: West Sarutabaruta [S]
    [579] = { goal = 10, trigger = 1, repeatable = true, zone = { [96] = true }, reward = { sparks = 12, exp = 600, item = { 16265, 1 } } }, -- Conflict: Fort Karugo-Narugo [S]
    [581] = { goal = 10, trigger = 1, repeatable = true, zone = { [97] = true }, reward = { sparks = 13, exp = 650, item = { 12302, 1 } } }, -- Conflict: Meriphataud Mountains [S]
    [583] = { goal = 10, trigger = 1, repeatable = true, zone = { [98] = true }, reward = { sparks = 13, exp = 650, item = { 16170, 1 } } }, -- Conflict: Sauromugue Champaign [S]
    [585] = { goal = 10, trigger = 1, repeatable = true, zone = { [99] = true }, reward = { sparks = 70, exp = 850, item = { 15803, 1 } } }, -- Conflict: Castle Oztroja [S]
    [587] = { goal = 10, trigger = 1, repeatable = true, zone = { [164] = true }, reward = { sparks = 16, exp = 800, item = { 13466, 1 } } }, -- Conflict: Garlaige Citadel [S]
    [589] = { goal = 10, trigger = 1, repeatable = true, zone = { [136] = true }, reward = { sparks = 70, exp = 850, item = { 15805, 1 } } }, -- Conflict: Beaucedine Glacier [S]
    [591] = { goal = 10, trigger = 1, repeatable = true, zone = { [137] = true }, reward = { sparks = 80, exp = 900, item = { 12385, 1 } } }, -- Conflict: Xarcabard [S]
    [593] = { goal = 10, trigger = 1, repeatable = true, zone = { [138] = true }, reward = { sparks = 80, exp = 900, item = { 15539, 1 } } }, -- Conflict: Castle Zvahl Baileys [S]
    [595] = { goal = 10, trigger = 1, repeatable = true, zone = { [155] = true }, reward = { sparks = 80, exp = 900, item = { 15780, 1 } } }, -- Conflict: Castle Zvahl Keep [S]
    [613] = { goal = 30, trigger = 1, repeatable = true, zone = { [132] = true }, reward = { sparks = 80, exp = 900, item = { 10914, 1 } } }, -- Conflict: Abyssea - La Theine
    [614] = { goal = 30, trigger = 1, repeatable = true, zone = { [15] = true }, reward = { sparks = 80, exp = 900, item = { 15891, 1 } } }, -- Conflict: Abyssea - Konschtat
    [615] = { goal = 30, trigger = 1, repeatable = true, zone = { [45] = true }, reward = { sparks = 80, exp = 900, item = { 11765, 1 } } }, -- Conflict: Abyssea - Tahrongi
    [616] = { goal = 30, trigger = 1, repeatable = true, zone = { [215] = true }, reward = { sparks = 80, exp = 900, item = { 11763, 1 } } }, -- Conflict: Abyssea - Attohwa
    [617] = { goal = 30, trigger = 1, repeatable = true, zone = { [216] = true }, reward = { sparks = 80, exp = 900, item = { 10966, 1 } } }, -- Conflict: Abyssea - Misareaux
    [618] = { goal = 30, trigger = 1, repeatable = true, zone = { [217] = true }, reward = { sparks = 80, exp = 900, item = { 10964, 1 } } }, -- Conflict: Abyssea - Vunkerl
    [619] = { goal = 30, trigger = 1, repeatable = true, zone = { [218] = true }, reward = { sparks = 80, exp = 900, item = { 10968, 1 } } }, -- Conflict: Abyssea - Altepa
    [620] = { goal = 30, trigger = 1, repeatable = true, zone = { [253] = true }, reward = { sparks = 80, exp = 900, item = { 11644, 1 } } }, -- Conflict: Abyssea - Uleguerand
    [621] = { goal = 30, trigger = 1, repeatable = true, zone = { [254] = true }, reward = { sparks = 80, exp = 900, item = { 11644, 1 } } }, -- Conflict: Abyssea - Grauberg
    -- Monthly Deeds of Heroism objectives (hand-added). trigger 2 = experience chain #5 (roe.cpp)
    [3782] = { goal = 1, monthly = true, event = "chocoboRace", reward = { sparks = 100, exp = 1000, deeds = 10 } }, -- Chocobo Races (M)
    [3783] = { goal = 1, trigger = 2, monthly = true, reward = { sparks = 100, exp = 1000, deeds = 10 } }, -- Experience Chains (M)
};
