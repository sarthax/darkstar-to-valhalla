-- Variable TextID   Description text

-- General Texts
ITEM_CANNOT_BE_OBTAINED = 6382; -- You cannot obtain the item <item>. Come back after sorting your inventory.
          ITEM_OBTAINED = 6388; -- Obtained: <item>.
           GIL_OBTAINED = 6389; -- Obtained <number> gil.
       KEYITEM_OBTAINED = 6391; -- Obtained key item: <keyitem>.
 FISHING_MESSAGE_OFFSET = 7047; -- You can't fish here.
            HOMEPOINT_SET = 8972; -- Home point set!

-- Logging
LOGGING_IS_POSSIBLE_HERE = 7341; -- Logging is possible here if you have

-- Assault
CANNOT_ENTER = 7461; -- You cannot enter at this time.  Please wait a while before trying again.
AREA_FULL = 7462; -- This area is fully occupied. You were unable to enter.
MEMBER_NO_REQS = 7466; -- Not all of your party members meet the requirements for this objective.  Unable to enter area.
MEMBER_TOO_FAR = 7470; -- One or more party members are too far away from the entrance.  Unable to enter area.

-- Other Texts
               RESPONSE = 7327; -- There is no response...
NOTHING_OUT_OF_ORDINARY = 7379; --There is nothing out of the ordinary here.
        NOTHING_HAPPENS = 7447; -- Nothing happens...

 JAZARAATS_HEADSTONE = 7522; -- The name Sir Jazaraat is engraved on the headstone...
-- Wayward Automaton (LSB ee1f794 Caedarva_Mire/IDs.lua text indices)
        SOMEONE_SLIPPED = 7600; -- It looks like someone slipped here...
  HIDEOUS_BEAST_EMERGES = 7601; -- A hideous beast emerges from the depths of the swamp!
SEAPRINCES_TOMBSTONE = 8046; -- It appears to be the grave of a great soul to an age long past.

-- Mercenary rank promotions / Assault backport additions (2026-09-13) -- confirmed absent from
-- this file natively (grep-verified codebase-wide), needed by npcs/Warhorse_Hoofprint.lua and
-- Imperial-gate/staging-point dialogue.
FELLOW_MESSAGE_OFFSET    = 6418; -- I'm ready. I suppose.
CARRIED_OVER_POINTS      = 7000; -- You have carried over <number> login point[/s].
LOGIN_CAMPAIGN_UNDERWAY  = 7001; -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!<space>
LOGIN_NUMBER             = 7002; -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
MOVE_CLOSER              = 7310; -- You must move closer.
IMPERIAL_CONTROL         = 7311; -- This gate guards an area under Imperial control.
STAGING_POINT_AZOUPH     = 7312; -- Azouph Isle Staging Point.
STAGING_POINT_DVUCCA     = 7315; -- Dvucca Isle Staging Point.
CANNOT_LEAVE             = 7321; -- You cannot leave this area while in the possession of <keyitem>.
COMMON_SENSE_SURVIVAL = 9054; -- It appears that you have arrived at a new survival guide provided by the Adventurers' Mutual Aid Network. Common sense dictates that you should now be able to teleport here from similar tomes throughout the world.
HOOFPRINT_FOUND          = 6398;
