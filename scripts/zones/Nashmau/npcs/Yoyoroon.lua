-----------------------------------
-- Area: Nashmau
-- NPC: Yoyoroon
-- Standard Merchant NPC (Automaton Attachments)
-----------------------------------
package.loaded["scripts/zones/Nashmau/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Nashmau/TextIDs");
require("scripts/globals/shop");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    player:showText(npc,YOYOROON_SHOP_DIALOG);

    local stock =
    {
        0x08BF,   4940, -- tension_spring
        0x08C3,   4940, -- loudspeaker
        0x08C6,   4940, -- accelerator
        0x08CB,   4940, -- armor_plate
        0x08CE,   4940, -- stabilizer
        0x08D2,   4940, -- mana_jammer
        0x08D6,   4940, -- auto-repair_kit
        0x08DA,   4940, -- mana_tank
        0x08C0,   9925, -- inhibitor
        0x240D,   9925, -- speedloader
        0x08C2,   9925, -- mana_booster
        0x08C7,   9925, -- scope
        0x08CA,   9925, -- shock_absorber
        0x08CF,   9925, -- volt_gun
        0x08D4,   9925, -- stealth_screen
        0x08D8,   9925, -- damage_gauge
        0x08DC,   9925, -- mana_conserver
        0x08BE,  19890, -- strobe
        0x0969,  19890, -- flame_holder
        0x096A,  19890, -- ice_maker
        0x08C8,  19890, -- pattern_reader
        0x096B,  19890, -- replicator
        0x08CC,  19890, -- analyzer
        0x08D0,  19890, -- heat_seeker
        0x08D3,  19890, -- heatsink
        0x08D7,  19890, -- flashbulb
        0x08DB,  19890, -- mana_converter
        0x08C1,  29640, -- tension_spring_ii
        0x08C4,  29640, -- scanner
        0x08C5,  29640, -- loudspeaker_ii
        0x08C9,  29640, -- accelerator_ii
        0x08CD,  29640, -- armor_plate_ii
        0x08D1,  29640, -- stabilizer_ii
        0x08D5,  29640, -- mana_jammer_ii
        0x096C,  41496, -- hammermill
        0x236C,  41496, -- barrier_module
        0x236E,  41496, -- resister
        0x08D9,  41496, -- auto-repair_kit_ii
        0x2370,  41496, -- arcanic_cell
        0x08DD,  41496, -- mana_tank_ii
        0x2348,  53352, -- strobe_ii
        0x2349,  65208, -- tension_spring_iii
        0x234A,  65208, -- loudspeaker_iii
        0x236A,  65208, -- amplifier
        0x234D,  65208, -- accelerator_iii
        0x234C,  65208, -- scope_ii
        0x234F,  65208, -- armor_plate_iii
        0x2350,  65208, -- stabilizer_iii
        0x2352,  65208, -- mana_jammer_iii
        0x2369,  82992, -- inhibitor_ii
        0x240E,  82992, -- speedloader_ii
        0x236B,  82992, -- repeater
        0x2353,  82992, -- stealth_screen_ii
        0x0912, 118560, -- attuner
        0x0CEB, 118560, -- heat_capacitor
        0x0913, 118560, -- tactical_processor
        0x0CEC, 118560, -- power_cooler
        0x0914, 118560, -- drum_magazine
        0x0CED, 118560, -- barrage_turbine
        0x0915, 118560, -- equalizer
        0x0CEE, 118560, -- barrier_module_ii
        0x0916, 118560, -- target_marker
        0x0CEF, 118560, -- galvanizer
        0x0917, 118560, -- mana_channeler
        0x0CF0, 118560, -- percolator
        0x0918, 118560, -- eraser
        0x0CF1, 118560, -- vivi-valve
        0x0919, 118560, -- smoke_screen
        0x0CF2, 118560, -- disruptor
    };

    showShop(player, STATIC, stock);
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
end;
