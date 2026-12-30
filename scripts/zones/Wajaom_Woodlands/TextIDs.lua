-- Variable TextID   Description text

-- General Texts
ITEM_CANNOT_BE_OBTAINED = 6382; -- You cannot obtain the item <item>. Come back after sorting your inventory.
          ITEM_OBTAINED = 6388; -- Obtained: <item>.
           GIL_OBTAINED = 6389; -- Obtained <number> gil.
       KEYITEM_OBTAINED = 6391; -- Obtained key item: <keyitem>.
-- LSB ee1f794 Wajaom IDs.lua ITEM_RETURNED=6407; KEYITEM LSB=6398→DSP=6391 (Δ-7) → 6400
        ITEM_RETURNED = 6400; -- The <item> is returned to you.
-- LSB ee1f794 Wajaom IDs.lua INCREASED_STANDING=8010; KEYITEM_OBTAINED LSB=6398→DSP=6391 (Δ-7) → 8003
   INCREASED_STANDING = 8003; -- Your imperial standing increased!
 FISHING_MESSAGE_OFFSET = 7047; -- You can't fish here.

-- Other Texts
NOTHING_HAPPENS =  119; -- Nothing happens...
       LEYPOINT = 7396; -- An eerie red glow emanates from this stone platform

-- Harvesting
HARVESTING_IS_POSSIBLE_HERE = 7404; -- Harvesting is possible here if you have

-- Quest: NAVIGATING_THE_UNFRIENDLY_SEAS
PLACE_HYDROGAUGE = 7340; -- You set the # in the glowing trench.
 ENIGMATIC_LIGHT = 7341; -- is giving off an enigmatic light.

 -- chocobo digging
DIG_THROW_AWAY = 7060; -- You dig up ?Possible Special Code: 01??Possible Special Code: 01??Possible Special Code: 01? ?Possible Special Code: 01??Possible Special Code: 05?$?BAD CHAR: 8280??BAD CHAR: 80??BAD CHAR: 80?, but your inventory is full.
FIND_NOTHING = 7062; -- You dig and you dig, but find nothing.


-- Mercenary rank promotions / Assault backport additions (2026-09-13) -- confirmed absent from
-- this file natively (grep-verified codebase-wide), needed by npcs/{Warhorse_Hoofprint,
-- Mythralline_Wellspring}.lua.
FELLOW_MESSAGE_OFFSET       = 6418; -- I'm ready. I suppose.
CARRIED_OVER_POINTS         = 7000; -- You have carried over <number> login point[/s].
LOGIN_CAMPAIGN_UNDERWAY     = 7001; -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!<space>
LOGIN_NUMBER                = 7002; -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
HARVESTING_IS_POSSIBLE_HERE = 7407; -- Harvesting is possible here if you have <item>.
HEAVY_FRAGRANCE             = 8486; -- The heady fragrance of wine pervades the air...
INSECT_WINGS                = 8488; -- Broken shards of insect wing are scattered all over...
PAMAMA_PEELS                = 8490; -- Piles of pamama peels litter the ground...
BROKEN_SHARDS               = 8493; -- Broken shards of insect wing are scattered all over...
DRAWS_NEAR                  = 8516; -- Something draws near!
COMMON_SENSE_SURVIVAL = 9633; -- It appears that you have arrived at a new survival guide provided by the Adventurers' Mutual Aid Network. Common sense dictates that you should now be able to teleport here from similar tomes throughout the world.
WELLSPRING                  = 7443;
HOOFPRINT_FOUND             = 6398;
