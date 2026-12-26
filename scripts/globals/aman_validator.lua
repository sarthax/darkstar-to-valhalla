-----------------------------------
--
--  Records of Eminence: A.M.A.N. Validator (Deeds of Heroism rewards).
--  Ported from LandSandBoat scripts/globals/deeds.lua. The tables are generated
--  from it; the client's menu is fixed and does not follow them. Rewards whose
--  items this server lacks are left out, so choosing one is refused.
--
--  Deeds and claimed rewards are character variables. LandSandBoat has no way to
--  earn deeds, so this server has none either: set AMANDeeds by hand to test.
--
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/keyitems");

local VAR_DEEDS = "AMANDeeds";
local VAR_CLAIM = "AMANDeedClaim"; -- 0..4, one bit per reward

local RESET_WORD_SHIFT = 18; -- word 4 keeps the reset count above this bit

-- Rewards by position in the menu.
local rewards = {
    [  1] = { item = 8711, qty = 7, stack = 99 }, -- copper_a.m.a.n._voucher
    [  2] = { item = 19246, qty = 1, stack = 1 }, -- moggiebag
    -- [  3] item 28469 is not in this server's item table
    [  4] = { item = 1553, qty = 1, stack = 1 }, -- themis_orb
    [  5] = { item = 8711, qty = 14, stack = 99 }, -- copper_a.m.a.n._voucher
    [  6] = { item = 19181, qty = 1, stack = 1 }, -- moogles_largesse
    [  7] = { key = 3170 }, -- deed_voucher
    [  8] = { item = 3351, qty = 1, stack = 1 }, -- phobos_orb
    [  9] = { item = 19776, qty = 1, stack = 1 }, -- mogratuity
    [ 10] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    [ 11] = { key = 3175 }, -- deed_voucher_plus_1_feet
    [ 12] = { item = 3352, qty = 1, stack = 1 }, -- deimos_orb
    [ 13] = { item = 18469, qty = 1, stack = 1 }, -- pouch_of_moogle_moolah
    [ 14] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    [ 15] = { key = 3173 }, -- deed_voucher_plus_1_hands
    [ 16] = { item = 3454, qty = 1, stack = 1 }, -- zelos_orb
    [ 17] = { item = 9089, qty = 1, stack = 12 }, -- mog_kupon_w-pulse
    [ 18] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    [ 19] = { key = 3171 }, -- deed_voucher_plus_1_head
    [ 20] = { item = 3455, qty = 1, stack = 1 }, -- bia_orb
    [ 21] = { item = 21369, qty = 1, stack = 1 }, -- moggie_goodie_bag
    [ 22] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    [ 23] = { key = 3174 }, -- deed_voucher_plus_1_legs
    [ 24] = { item = 4062, qty = 1, stack = 1 }, -- microcosmic_orb
    [ 25] = { item = 21370, qty = 1, stack = 1 }, -- gobbie_goodie_bag
    -- [ 26] item 9274 is not in this server's item table
    [ 27] = { key = 3172 }, -- deed_voucher_plus_1_chest
    [ 28] = { item = 4063, qty = 1, stack = 1 }, -- macrocosmic_orb
    -- [ 29] item 9780 is not in this server's item table
    -- [ 30] item 9274 is not in this server's item table
    [ 31] = { key = 3180 }, -- deed_voucher_plus_2_feet
    -- [ 32] item 9275 is not in this server's item table
    [ 33] = { item = 25657, qty = 1, stack = 1 }, -- wyrmking_masque
    -- [ 34] item 9274 is not in this server's item table
    [ 35] = { key = 3178 }, -- deed_voucher_plus_2_hands
    -- [ 36] item 9275 is not in this server's item table
    [ 37] = { item = 25756, qty = 1, stack = 1 }, -- wyrmking_suit
    -- [ 38] item 9274 is not in this server's item table
    [ 39] = { key = 3176 }, -- deed_voucher_plus_2_head
    -- [ 40] item 9275 is not in this server's item table
    [ 41] = { item = 26520, qty = 1, stack = 1 }, -- akitu_shirt
    -- [ 42] item 9274 is not in this server's item table
    [ 43] = { key = 3179 }, -- deed_voucher_plus_2_legs
    -- [ 44] item 9276 is not in this server's item table
    -- [ 45] item 25755 is not in this server's item table
    -- [ 46] item 9274 is not in this server's item table
    [ 47] = { key = 3177 }, -- deed_voucher_plus_2_chest
    -- [ 48] item 10193 is not in this server's item table
    [ 49] = { item = 8711, qty = 10, stack = 99 }, -- copper_a.m.a.n._voucher
    -- [ 50] item 6597 is not in this server's item table
    -- [ 51] item 9218 is not in this server's item table
    [ 52] = { item = 1553, qty = 1, stack = 1 }, -- themis_orb
    [ 53] = { item = 6500, qty = 5, stack = 12 }, -- abdhaljs_seal
    [ 54] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    [ 55] = { key = 3213 }, -- deed_token
    [ 56] = { item = 3351, qty = 1, stack = 1 }, -- phobos_orb
    -- [ 57] item 6521 is not in this server's item table
    [ 58] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    [ 59] = { key = 3218 }, -- deed_token_plus_1_feet
    [ 60] = { item = 3352, qty = 1, stack = 1 }, -- deimos_orb
    -- [ 61] item 6522 is not in this server's item table
    [ 62] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    [ 63] = { key = 3216 }, -- deed_token_plus_1_hands
    [ 64] = { item = 3454, qty = 1, stack = 1 }, -- zelos_orb
    -- [ 65] item 6523 is not in this server's item table
    [ 66] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    [ 67] = { key = 3214 }, -- deed_token_plus_1_head
    [ 68] = { item = 3455, qty = 1, stack = 1 }, -- bia_orb
    [ 69] = { item = 9217, qty = 5, stack = 99 }, -- dial_key_#ab
    [ 70] = { item = 4062, qty = 1, stack = 1 }, -- microcosmic_orb
    [ 71] = { key = 3217 }, -- deed_token_plus_1_legs
    [ 72] = { key = 3224 }, -- primer_on_martial_techniques
    -- [ 73] item 6524 is not in this server's item table
    -- [ 74] item 9274 is not in this server's item table
    [ 75] = { key = 3215 }, -- deed_token_plus_1_chest
    [ 76] = { item = 4063, qty = 1, stack = 1 }, -- macrocosmic_orb
    -- [ 77] item 6525 is not in this server's item table
    -- [ 78] item 9274 is not in this server's item table
    [ 79] = { key = 3223 }, -- deed_token_plus_2_feet
    -- [ 80] item 9275 is not in this server's item table
    -- [ 81] item 6526 is not in this server's item table
    -- [ 82] item 9274 is not in this server's item table
    [ 83] = { key = 3221 }, -- deed_token_plus_2_hands
    -- [ 84] item 9275 is not in this server's item table
    -- [ 85] item 6528 is not in this server's item table
    -- [ 86] item 9274 is not in this server's item table
    [ 87] = { key = 3219 }, -- deed_token_plus_2_head
    -- [ 88] item 9275 is not in this server's item table
    -- [ 89] item 6529 is not in this server's item table
    -- [ 90] item 9274 is not in this server's item table
    [ 91] = { key = 3222 }, -- deed_token_plus_2_legs
    -- [ 92] item 9276 is not in this server's item table
    -- [ 93] item 6527 is not in this server's item table
    -- [ 94] item 9274 is not in this server's item table
    [ 95] = { key = 3220 }, -- deed_token_plus_2_chest
    [ 96] = { key = 3225 }, -- treatise_on_martial_techniques
    [ 97] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    [ 98] = { item = 6500, qty = 1, stack = 12 }, -- abdhaljs_seal
    -- [ 99] item 6598 is not in this server's item table
    -- [100] item 26272 is not in this server's item table
    [101] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    [102] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    -- [103] item 6598 is not in this server's item table
    -- [104] item 9275 is not in this server's item table
    [105] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    [106] = { item = 6500, qty = 3, stack = 12 }, -- abdhaljs_seal
    -- [107] item 6598 is not in this server's item table
    -- [108] item 9275 is not in this server's item table
    [109] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    -- [110] item 9218 is not in this server's item table
    -- [111] item 6598 is not in this server's item table
    -- [112] item 9276 is not in this server's item table
    [113] = { item = 8711, qty = 1, stack = 99 }, -- copper_a.m.a.n._voucher
    [114] = { item = 6500, qty = 3, stack = 12 }, -- abdhaljs_seal
    -- [115] item 6598 is not in this server's item table
    -- [116] item 3556 is not in this server's item table
    [117] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    [118] = { item = 8973, qty = 5, stack = 99 }, -- special_gobbiedial_key
    [119] = { item = 8715, qty = 1, stack = 12 }, -- green_mog_pell
    -- [120] item 6597 is not in this server's item table
    [121] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    [122] = { item = 6500, qty = 3, stack = 12 }, -- abdhaljs_seal
    -- [123] item 6598 is not in this server's item table
    [124] = { item = 9089, qty = 1, stack = 12 }, -- mog_kupon_w-pulse
    [125] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    -- [126] item 9274 is not in this server's item table
    -- [127] item 6598 is not in this server's item table
    -- [128] item 9275 is not in this server's item table
    [129] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    [130] = { item = 6500, qty = 3, stack = 12 }, -- abdhaljs_seal
    -- [131] item 6598 is not in this server's item table
    -- [132] item 9275 is not in this server's item table
    [133] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    -- [134] item 9218 is not in this server's item table
    -- [135] item 6598 is not in this server's item table
    -- [136] item 9276 is not in this server's item table
    [137] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    [138] = { item = 6500, qty = 3, stack = 12 }, -- abdhaljs_seal
    -- [139] item 6598 is not in this server's item table
    [140] = { item = 2572, qty = 1, stack = 1 }, -- pandemonium_key
    [141] = { item = 8711, qty = 3, stack = 99 }, -- copper_a.m.a.n._voucher
    -- [142] item 9274 is not in this server's item table
    [143] = { item = 8715, qty = 1, stack = 12 }, -- green_mog_pell
    -- [144] item 6597 is not in this server's item table
};

-- Bit order of the stored vouchers; do not reorder.
local voucherKeyItems = {
    3170, -- deed_voucher
    3171, -- deed_voucher_plus_1_head
    3172, -- deed_voucher_plus_1_chest
    3173, -- deed_voucher_plus_1_hands
    3174, -- deed_voucher_plus_1_legs
    3175, -- deed_voucher_plus_1_feet
    3176, -- deed_voucher_plus_2_head
    3177, -- deed_voucher_plus_2_chest
    3178, -- deed_voucher_plus_2_hands
    3179, -- deed_voucher_plus_2_legs
    3180, -- deed_voucher_plus_2_feet
    3213, -- deed_token
    3214, -- deed_token_plus_1_head
    3215, -- deed_token_plus_1_chest
    3216, -- deed_token_plus_1_hands
    3217, -- deed_token_plus_1_legs
    3218, -- deed_token_plus_1_feet
    3219, -- deed_token_plus_2_head
    3220, -- deed_token_plus_2_chest
    3221, -- deed_token_plus_2_hands
    3222, -- deed_token_plus_2_legs
    3223, -- deed_token_plus_2_feet
};

-- What each voucher buys, by voucher then job (client numbering: job id - 1).
local voucherSets = {
    [0] = { -- deed_voucher
        [0] = { 27663, 27807, 27943, 28090, 28223 },
        [1] = { 27664, 27808, 27944, 28091, 28224 },
        [2] = { 27665, 27809, 27945, 28092, 28225 },
        [3] = { 27666, 27810, 27946, 28093, 28226 },
        [4] = { 27667, 27811, 27947, 28094, 28227 },
        [5] = { 27668, 27812, 27948, 28095, 28228 },
        [6] = { 27669, 27813, 27949, 28096, 28229 },
        [7] = { 27670, 27814, 27950, 28097, 28230 },
        [8] = { 27671, 27815, 27951, 28098, 28231 },
        [9] = { 27672, 27816, 27952, 28099, 28232 },
        [10] = { 27673, 27817, 27953, 28100, 28233 },
        [11] = { 27674, 27818, 27954, 28101, 28234 },
        [12] = { 27675, 27819, 27955, 28102, 28235 },
        [13] = { 27676, 27820, 27956, 28103, 28236 },
        [14] = { 27677, 27821, 27957, 28104, 28237 },
        [15] = { 27678, 27822, 27958, 28105, 28238 },
        [16] = { 27679, 27823, 27959, 28106, 28239 },
        [17] = { 27680, 27824, 27960, 28107, 28240 },
        [18] = { gendered = true, [0] = { 27682, 27826, 27962, 28109, 28242 }, [1] = { 27681, 27825, 27961, 28108, 28241 } },
        [19] = { 27683, 27827, 27963, 28110, 28243 },
        [20] = { 27786, 27926, 28066, 28206, 28346 },
        [21] = { 27787, 27927, 28067, 28207, 28347 },
    },
    [1] = { -- deed_voucher_plus_1_head
        [0] = { 27684 },
        [1] = { 27685 },
        [2] = { 27686 },
        [3] = { 27687 },
        [4] = { 27688 },
        [5] = { 27689 },
        [6] = { 27690 },
        [7] = { 27691 },
        [8] = { 27692 },
        [9] = { 27693 },
        [10] = { 27694 },
        [11] = { 27695 },
        [12] = { 27696 },
        [13] = { 27697 },
        [14] = { 27698 },
        [15] = { 27699 },
        [16] = { 27700 },
        [17] = { 27701 },
        [18] = { gendered = true, [0] = { 27703 }, [1] = { 27702 } },
        [19] = { 27704 },
        [20] = { 27705 },
        [21] = { 27706 },
    },
    [2] = { -- deed_voucher_plus_1_chest
        [0] = { 27828 },
        [1] = { 27829 },
        [2] = { 27830 },
        [3] = { 27831 },
        [4] = { 27832 },
        [5] = { 27833 },
        [6] = { 27834 },
        [7] = { 27835 },
        [8] = { 27836 },
        [9] = { 27837 },
        [10] = { 27838 },
        [11] = { 27839 },
        [12] = { 27840 },
        [13] = { 27841 },
        [14] = { 27842 },
        [15] = { 27843 },
        [16] = { 27844 },
        [17] = { 27845 },
        [18] = { gendered = true, [0] = { 27847 }, [1] = { 27846 } },
        [19] = { 27848 },
        [20] = { 27849 },
        [21] = { 27850 },
    },
    [3] = { -- deed_voucher_plus_1_hands
        [0] = { 27964 },
        [1] = { 27965 },
        [2] = { 27966 },
        [3] = { 27967 },
        [4] = { 27968 },
        [5] = { 27969 },
        [6] = { 27970 },
        [7] = { 27971 },
        [8] = { 27972 },
        [9] = { 27973 },
        [10] = { 27974 },
        [11] = { 27975 },
        [12] = { 27976 },
        [13] = { 27977 },
        [14] = { 27978 },
        [15] = { 27979 },
        [16] = { 27980 },
        [17] = { 27981 },
        [18] = { gendered = true, [0] = { 27983 }, [1] = { 27982 } },
        [19] = { 27984 },
        [20] = { 27985 },
        [21] = { 27986 },
    },
    [4] = { -- deed_voucher_plus_1_legs
        [0] = { 28111 },
        [1] = { 28112 },
        [2] = { 28113 },
        [3] = { 28114 },
        [4] = { 28115 },
        [5] = { 28116 },
        [6] = { 28117 },
        [7] = { 28118 },
        [8] = { 28119 },
        [9] = { 28120 },
        [10] = { 28121 },
        [11] = { 28122 },
        [12] = { 28123 },
        [13] = { 28124 },
        [14] = { 28125 },
        [15] = { 28126 },
        [16] = { 28127 },
        [17] = { 28128 },
        [18] = { gendered = true, [0] = { 28130 }, [1] = { 28129 } },
        [19] = { 28131 },
        [20] = { 28132 },
        [21] = { 28133 },
    },
    [5] = { -- deed_voucher_plus_1_feet
        [0] = { 28244 },
        [1] = { 28245 },
        [2] = { 28246 },
        [3] = { 28247 },
        [4] = { 28248 },
        [5] = { 28249 },
        [6] = { 28250 },
        [7] = { 28251 },
        [8] = { 28252 },
        [9] = { 28253 },
        [10] = { 28254 },
        [11] = { 28255 },
        [12] = { 28256 },
        [13] = { 28257 },
        [14] = { 28258 },
        [15] = { 28259 },
        [16] = { 28260 },
        [17] = { 28261 },
        [18] = { gendered = true, [0] = { 28263 }, [1] = { 28262 } },
        [19] = { 28264 },
        [20] = { 28265 },
        [21] = { 28266 },
    },
    [6] = { -- deed_voucher_plus_2_head
        [0] = { 23040 },
        [1] = { 23041 },
        [2] = { 23042 },
        [3] = { 23043 },
        [4] = { 23044 },
        [5] = { 23045 },
        [6] = { 23046 },
        [7] = { 23047 },
        [8] = { 23048 },
        [9] = { 23049 },
        [10] = { 23050 },
        [11] = { 23051 },
        [12] = { 23052 },
        [13] = { 23053 },
        [14] = { 23054 },
        [15] = { 23055 },
        [16] = { 23056 },
        [17] = { 23057 },
        [18] = { gendered = true, [0] = { 23059 }, [1] = { 23058 } },
        [19] = { 23060 },
        [20] = { 23061 },
        [21] = { 23062 },
    },
    [7] = { -- deed_voucher_plus_2_chest
        [0] = { 23107 },
        [1] = { 23108 },
        [2] = { 23109 },
        [3] = { 23110 },
        [4] = { 23111 },
        [5] = { 23112 },
        [6] = { 23113 },
        [7] = { 23114 },
        [8] = { 23115 },
        [9] = { 23116 },
        [10] = { 23117 },
        [11] = { 23118 },
        [12] = { 23119 },
        [13] = { 23120 },
        [14] = { 23121 },
        [15] = { 23122 },
        [16] = { 23123 },
        [17] = { 23124 },
        [18] = { gendered = true, [0] = { 23126 }, [1] = { 23125 } },
        [19] = { 23127 },
        [20] = { 23128 },
        [21] = { 23129 },
    },
    [8] = { -- deed_voucher_plus_2_hands
        [0] = { 23174 },
        [1] = { 23175 },
        [2] = { 23176 },
        [3] = { 23177 },
        [4] = { 23178 },
        [5] = { 23179 },
        [6] = { 23180 },
        [7] = { 23181 },
        [8] = { 23182 },
        [9] = { 23183 },
        [10] = { 23184 },
        [11] = { 23185 },
        [12] = { 23186 },
        [13] = { 23187 },
        [14] = { 23188 },
        [15] = { 23189 },
        [16] = { 23190 },
        [17] = { 23191 },
        [18] = { gendered = true, [0] = { 23193 }, [1] = { 23192 } },
        [19] = { 23194 },
        [20] = { 23195 },
        [21] = { 23196 },
    },
    [9] = { -- deed_voucher_plus_2_legs
        [0] = { 23241 },
        [1] = { 23242 },
        [2] = { 23243 },
        [3] = { 23244 },
        [4] = { 23245 },
        [5] = { 23246 },
        [6] = { 23247 },
        [7] = { 23248 },
        [8] = { 23249 },
        [9] = { 23250 },
        [10] = { 23251 },
        [11] = { 23252 },
        [12] = { 23253 },
        [13] = { 23254 },
        [14] = { 23255 },
        [15] = { 23256 },
        [16] = { 23257 },
        [17] = { 23258 },
        [18] = { gendered = true, [0] = { 23260 }, [1] = { 23259 } },
        [19] = { 23261 },
        [20] = { 23262 },
        [21] = { 23263 },
    },
    [10] = { -- deed_voucher_plus_2_feet
        [0] = { 23308 },
        [1] = { 23309 },
        [2] = { 23310 },
        [3] = { 23311 },
        [4] = { 23312 },
        [5] = { 23313 },
        [6] = { 23314 },
        [7] = { 23315 },
        [8] = { 23316 },
        [9] = { 23317 },
        [10] = { 23318 },
        [11] = { 23319 },
        [12] = { 23320 },
        [13] = { 23321 },
        [14] = { 23322 },
        [15] = { 23323 },
        [16] = { 23324 },
        [17] = { 23325 },
        [18] = { gendered = true, [0] = { 23327 }, [1] = { 23326 } },
        [19] = { 23328 },
        [20] = { 23329 },
        [21] = { 23330 },
    },
    [11] = { -- deed_token
        [0] = { 26624, 26800, 26976, 27152, 27328 },
        [1] = { 26626, 26802, 26978, 27154, 27330 },
        [2] = { 26628, 26804, 26980, 27156, 27332 },
        [3] = { 26630, 26806, 26982, 27158, 27334 },
        [4] = { 26632, 26808, 26984, 27160, 27336 },
        [5] = { 26634, 26810, 26986, 27162, 27338 },
        [6] = { 26636, 26812, 26988, 27164, 27340 },
        [7] = { 26638, 26814, 26990, 27166, 27342 },
        [8] = { 26640, 26816, 26992, 27168, 27344 },
        [9] = { 26642, 26818, 26994, 27170, 27346 },
        [10] = { 26644, 26820, 26996, 27172, 27348 },
        [11] = { 26646, 26822, 26998, 27174, 27350 },
        [12] = { 26648, 26824, 27000, 27176, 27352 },
        [13] = { 26650, 26826, 27002, 27178, 27354 },
        [14] = { 26652, 26828, 27004, 27180, 27356 },
        [15] = { 26654, 26830, 27006, 27182, 27358 },
        [16] = { 26656, 26832, 27008, 27184, 27360 },
        [17] = { 26658, 26834, 27010, 27186, 27362 },
        [18] = { 26660, 26836, 27012, 27188, 27364 },
        [19] = { 26662, 26838, 27014, 27190, 27366 },
        [20] = { 26664, 26840, 27016, 27192, 27368 },
        [21] = { 26666, 26842, 27018, 27194, 27370 },
    },
    [12] = { -- deed_token_plus_1_head
        [0] = { 26625 },
        [1] = { 26627 },
        [2] = { 26629 },
        [3] = { 26631 },
        [4] = { 26633 },
        [5] = { 26635 },
        [6] = { 26637 },
        [7] = { 26639 },
        [8] = { 26641 },
        [9] = { 26643 },
        [10] = { 26645 },
        [11] = { 26647 },
        [12] = { 26649 },
        [13] = { 26651 },
        [14] = { 26653 },
        [15] = { 26655 },
        [16] = { 26657 },
        [17] = { 26659 },
        [18] = { 26661 },
        [19] = { 26663 },
        [20] = { 26665 },
        [21] = { 26667 },
    },
    [13] = { -- deed_token_plus_1_chest
        [0] = { 26801 },
        [1] = { 26803 },
        [2] = { 26805 },
        [3] = { 26807 },
        [4] = { 26809 },
        [5] = { 26811 },
        [6] = { 26813 },
        [7] = { 26815 },
        [8] = { 26817 },
        [9] = { 26819 },
        [10] = { 26821 },
        [11] = { 26823 },
        [12] = { 26825 },
        [13] = { 26827 },
        [14] = { 26829 },
        [15] = { 26831 },
        [16] = { 26833 },
        [17] = { 26835 },
        [18] = { 26837 },
        [19] = { 26839 },
        [20] = { 26841 },
        [21] = { 26843 },
    },
    [14] = { -- deed_token_plus_1_hands
        [0] = { 26977 },
        [1] = { 26979 },
        [2] = { 26981 },
        [3] = { 26983 },
        [4] = { 26985 },
        [5] = { 26987 },
        [6] = { 26989 },
        [7] = { 26991 },
        [8] = { 26993 },
        [9] = { 26995 },
        [10] = { 26997 },
        [11] = { 26999 },
        [12] = { 27001 },
        [13] = { 27003 },
        [14] = { 27005 },
        [15] = { 27007 },
        [16] = { 27009 },
        [17] = { 27011 },
        [18] = { 27013 },
        [19] = { 27015 },
        [20] = { 27017 },
        [21] = { 27019 },
    },
    [15] = { -- deed_token_plus_1_legs
        [0] = { 27153 },
        [1] = { 27155 },
        [2] = { 27157 },
        [3] = { 27159 },
        [4] = { 27161 },
        [5] = { 27163 },
        [6] = { 27165 },
        [7] = { 27167 },
        [8] = { 27169 },
        [9] = { 27171 },
        [10] = { 27173 },
        [11] = { 27175 },
        [12] = { 27177 },
        [13] = { 27179 },
        [14] = { 27181 },
        [15] = { 27183 },
        [16] = { 27185 },
        [17] = { 27187 },
        [18] = { 27189 },
        [19] = { 27191 },
        [20] = { 27193 },
        [21] = { 27195 },
    },
    [16] = { -- deed_token_plus_1_feet
        [0] = { 27329 },
        [1] = { 27331 },
        [2] = { 27333 },
        [3] = { 27335 },
        [4] = { 27337 },
        [5] = { 27339 },
        [6] = { 27341 },
        [7] = { 27343 },
        [8] = { 27345 },
        [9] = { 27347 },
        [10] = { 27349 },
        [11] = { 27351 },
        [12] = { 27353 },
        [13] = { 27355 },
        [14] = { 27357 },
        [15] = { 27359 },
        [16] = { 27361 },
        [17] = { 27363 },
        [18] = { 27365 },
        [19] = { 27367 },
        [20] = { 27369 },
        [21] = { 27371 },
    },
    [17] = { -- deed_token_plus_2_head
    },
    [18] = { -- deed_token_plus_2_chest
    },
    [19] = { -- deed_token_plus_2_hands
    },
    [20] = { -- deed_token_plus_2_legs
    },
    [21] = { -- deed_token_plus_2_feet
    },
};

local function getClaimed(player)
    local mask = {};
    for i = 0, 4 do
        mask[i] = player:getVar(VAR_CLAIM .. i);
    end
    return mask;
end

local function isClaimed(player, bitNum)
    local word = player:getVar(VAR_CLAIM .. math.floor(bitNum / 32));
    return bit.band(word, bit.lshift(1, bitNum % 32)) ~= 0;
end

local function setClaimed(player, bitNum)
    local name = VAR_CLAIM .. math.floor(bitNum / 32);
    player:setVar(name, bit.bor(player:getVar(name), bit.lshift(1, bitNum % 32)));
end

local function resetCount(player)
    return bit.rshift(player:getVar(VAR_CLAIM .. 4), RESET_WORD_SHIFT);
end

local function storedVoucherMask(player)
    local mask = 0;
    for i, keyItem in ipairs(voucherKeyItems) do
        if (player:hasKeyItem(keyItem)) then
            mask = bit.bor(mask, bit.lshift(1, i - 1));
        end
    end
    return mask;
end

local function eventParams(player)
    local claimed = getClaimed(player);
    return player:getVar(VAR_DEEDS), claimed[0], claimed[1], claimed[2], claimed[3], claimed[4],
        storedVoucherMask(player), bit.band(claimed[0], 1);
end

-- Gives the whole quantity, or nothing.
local function giveReward(player, reward, cannotObtainText)
    if (reward.key) then
        if (player:hasKeyItem(reward.key)) then
            return false;
        end
        player:addKeyItem(reward.key);
        return true;
    end

    local slots = math.ceil(reward.qty / reward.stack);
    local left = reward.qty;
    if (player:getFreeSlotsCount() >= slots) then
        while (left > 0) do
            local quantity = math.min(left, reward.stack);
            if (not player:addItem(reward.item, quantity)) then
                break;
            end
            left = left - quantity;
        end
    end

    if (left == reward.qty) then
        player:messageSpecial(cannotObtainText, reward.item);
        return false;
    end
    return true;
end

local function claimReward(player, action, index, cannotObtainText)
    local bitNum = index;
    local cost = index * 10;

    -- Action 3 is the repeatable part of the list, offset by one bit in storage.
    if (action == 3) then
        if (index < 1) then
            return;
        end
        index = index + 96;
        bitNum = index + 1;
        cost = 480 * resetCount(player) + index * 10;
    end

    local reward = rewards[index];
    if (reward and not isClaimed(player, bitNum) and player:getVar(VAR_DEEDS) >= cost) then
        if (giveReward(player, reward, cannotObtainText)) then
            setClaimed(player, bitNum);
        end
    elseif (not reward) then
        player:messageSpecial(cannotObtainText);
    end
end

local function redeemVoucher(player, option, cannotObtainText)
    local voucher = bit.rshift(option, 8);
    local keyItem = voucherKeyItems[voucher + 1];
    local set = voucherSets[voucher] and voucherSets[voucher][bit.band(option, 0xFF)];

    if (not keyItem or not player:hasKeyItem(keyItem)) then
        return;
    end

    if (set and set.gendered) then
        set = set[player:getGender()];
    end

    -- Every piece is rare/ex, so give the set only if all of it fits.
    if (not set or player:getFreeSlotsCount() < #set) then
        player:messageSpecial(cannotObtainText);
        return;
    end

    for _, item in ipairs(set) do
        if (player:hasItem(item)) then
            player:messageSpecial(cannotObtainText, item);
            return;
        end
    end

    for _, item in ipairs(set) do
        player:addItem(item);
    end
    player:delKeyItem(keyItem);
end

function validatorOnTrigger(player, csid)
    player:startEvent(csid, eventParams(player));
end

function validatorOnEventUpdate(player, option, cannotObtainText)
    local action = bit.rshift(option, 16);
    local value = bit.band(option, 0xFFFF);

    if (action == 1 or action == 3) then
        claimReward(player, action, value, cannotObtainText);
    elseif (action == 2) then
        redeemVoucher(player, value, cannotObtainText);
    elseif (action == 4 and value == 0) then
        -- Start the repeatable rewards over; the two bits below them are kept.
        local resets = resetCount(player) + 1;
        player:setVar(VAR_CLAIM .. 3, bit.band(player:getVar(VAR_CLAIM .. 3), 3));
        player:setVar(VAR_CLAIM .. 4, bit.lshift(resets, RESET_WORD_SHIFT));
    elseif (action == 10 and value == 0) then
        -- Show or hide rewards already received.
        player:setVar(VAR_CLAIM .. 0, bit.bxor(player:getVar(VAR_CLAIM .. 0), 1));
    else
        return;
    end

    player:updateEvent(eventParams(player));
end
